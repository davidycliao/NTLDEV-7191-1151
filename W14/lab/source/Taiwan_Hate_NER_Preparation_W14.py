"""Optional preparation: real CKIP NER on the original Taiwan comments.

Students use the saved CSV in R. To regenerate it, install ckip-transformers
0.3.4 in a suitable Python environment and run this script from W14.
Model weights/cache remain local under lab/models and are not distributed.
"""
from pathlib import Path
from datetime import datetime
from zoneinfo import ZoneInfo
import csv
import hashlib
import importlib.metadata as metadata
import json
import os
import sys
import time

ROOT = Path(__file__).resolve().parents[2]
local_driver = ROOT / 'lab/models/hate-ner-runtime'
if local_driver.exists():
    sys.path.insert(0, str(local_driver))
os.environ.setdefault('HF_HOME', str(ROOT / 'lab/models/hate-ner-cache'))
os.environ.setdefault('HF_HUB_DISABLE_XET', '1')
os.environ.setdefault('TOKENIZERS_PARALLELISM', 'false')

import torch
from ckip_transformers.nlp import CkipNerChunker

torch.set_num_threads(4)
torch.manual_seed(2026)
source = ROOT / 'lab/data/taiwan-hate/reference.csv'
with source.open(encoding='utf-8-sig', newline='') as stream:
    comments = list(csv.DictReader(stream))
assert len(comments) == 1968
assert len({r['doc_id'] for r in comments}) == len(comments)
assert all(r['text'] for r in comments)
started = datetime.now(ZoneInfo('Asia/Taipei')).isoformat(timespec='seconds')
print('Loading ckiplab/bert-base-chinese-ner on CPU', flush=True)
driver = CkipNerChunker(model='bert-base', device=-1)
print('Loaded model:', driver.model.config._commit_hash, flush=True)

# The official driver decodes CKIP's BIOES tags and preserves character offsets.
# Sorting similar lengths together reduces padding. Labels never enter the model.
ordered = sorted(comments, key=lambda row: len(row['text']))
spans = []
documents = []
focus_tags = {'PERSON', 'ORG', 'GPE', 'LOC', 'NORP', 'FAC'}
began = time.monotonic()
for begin in range(0, len(ordered), 128):
    batch = ordered[begin:begin + 128]
    predictions = driver([r['text'] for r in batch], batch_size=16,
                         use_delim=False, show_progress=False)
    assert len(predictions) == len(batch)
    for row, entities in zip(batch, predictions):
        for entity in entities:
            start, end = entity.idx
            assert row['text'][start:end] == entity.word
            spans.append(dict(doc_id=row['doc_id'], entity=entity.word,
                              tag=entity.ner, start=start, end=end))
        documents.append(dict(doc_id=row['doc_id'], characters=len(row['text']),
                              predicted_spans=len(entities),
                              selected_spans=sum(e.ner in focus_tags for e in entities)))
    print(f'Processed {min(begin + 128, len(ordered))}/{len(ordered)} comments; '
          f'{len(spans)} spans; {time.monotonic() - began:.1f}s', flush=True)

results = ROOT / 'lab/results'
results.mkdir(exist_ok=True)
source_order = {row['doc_id']: i for i, row in enumerate(comments)}
spans.sort(key=lambda row: (source_order[row['doc_id']], row['start'], row['end']))
documents.sort(key=lambda row: source_order[row['doc_id']])
for name, rows, fields in [
    ('hate-ner-spans.csv', spans, ['doc_id', 'entity', 'tag', 'start', 'end']),
    ('hate-ner-documents.csv', documents,
     ['doc_id', 'characters', 'predicted_spans', 'selected_spans']),
]:
    with (results / name).open('w', encoding='utf-8', newline='') as stream:
        writer = csv.DictWriter(stream, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)

runtime = dict(
    record_type='Actual CKIP Traditional Chinese NER inference, not a hate-speech classifier',
    started=started,
    completed=datetime.now(ZoneInfo('Asia/Taipei')).isoformat(timespec='seconds'),
    model='ckiplab/bert-base-chinese-ner',
    model_revision=driver.model.config._commit_hash,
    driver='Official CkipNerChunker with BIOES decoding',
    model_url='https://huggingface.co/ckiplab/bert-base-chinese-ner',
    device='cpu', seed=2026, torch_threads=4, inference_batch_size=16,
    use_delim=False, comments=len(comments), spans=len(spans),
    max_comment_characters=max(len(r['text']) for r in comments),
    tokenizer_max_length=driver.tokenizer.model_max_length,
    length_handling='Official driver splits oversized token sequences rather than truncating comments',
    source_sha256=hashlib.sha256(source.read_bytes()).hexdigest(),
    labels_used_as_model_input=False, original_character_offsets_verified=True,
    selected_display_tags=sorted(focus_tags),
    versions={p: metadata.version(p) for p in
              ['ckip-transformers', 'transformers', 'torch', 'numpy']},
    interpretation='Predicted spans need source review. Entity mention does not identify a hostile target or validate a reference label.',
)
(results / 'hate-ner-runtime.json').write_text(
    json.dumps(runtime, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
print(json.dumps({k: runtime[k] for k in ['comments', 'spans', 'model_revision', 'completed']}), flush=True)
