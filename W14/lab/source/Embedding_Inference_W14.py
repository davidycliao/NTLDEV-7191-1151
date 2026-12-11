"""Optional fresh multilingual inference; the classroom R route uses saved vectors.

Run from W14: python3 lab/source/Embedding_Inference_W14.py --lab-dir lab
No API key. No fit to the political labels. Only the pinned official trained
SentenceTransformer is used, including its mean pooling and learned Dense layer.
"""
from pathlib import Path
import argparse
import csv
import hashlib
import importlib.metadata
import inspect
import json
import os

os.environ.setdefault("HF_HUB_OFFLINE", "1")
os.environ.setdefault("TOKENIZERS_PARALLELISM", "false")
os.environ.setdefault("OMP_NUM_THREADS", "4")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--lab-dir", default="lab")
    parser.add_argument("--model-dir", default=None)
    args = parser.parse_args()
    lab = Path(args.lab_dir).resolve()
    model_path = Path(args.model_dir).resolve() if args.model_dir else lab / "models/distiluse-base-multilingual-cased-v2"
    import numpy as np
    import torch
    from sentence_transformers import SentenceTransformer

    torch.set_num_threads(4)
    data_path = lab / "data/coal-target-windows.csv"
    with data_path.open(encoding="utf-8", newline="") as f:
        rows = list(csv.DictReader(f))
    # Older installed SentenceTransformers expects the Dense state in .bin form.
    # Re-serialize the SAME pinned safetensors weights locally; no model fitting.
    dense_bin = model_path / "2_Dense/pytorch_model.bin"
    if not dense_bin.exists():
        from safetensors.torch import load_file
        torch.save(load_file(str(model_path / "2_Dense/model.safetensors")), dense_bin)
    kwargs = {"device": "cpu"}
    if "local_files_only" in inspect.signature(SentenceTransformer).parameters:
        kwargs["local_files_only"] = True
    model = SentenceTransformer(str(model_path), **kwargs)
    texts = [r["context"] for r in rows]
    lengths = [len(model.tokenizer.encode(t, truncation=False)) for t in texts]
    vectors = model.encode(texts, batch_size=24, show_progress_bar=True,
                           convert_to_numpy=True, normalize_embeddings=True)
    if vectors.shape != (len(rows), 512) or not np.isfinite(vectors).all():
        raise RuntimeError(f"Unexpected vector matrix {vectors.shape}")
    out = lab / "results"
    out.mkdir(exist_ok=True)
    # Keep the EXACT encoded strings as a parsed-table cache guard. File-byte
    # hashes alone would falsely reject harmless CSV line-ending differences.
    with (out / "embedding-encoded-inputs.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(["window_id", "context"])
        w.writerows((row["window_id"], row["context"]) for row in rows)
    with (out / "embedding-window-vectors.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        w.writerow(["window_id"] + [f"d{i:03d}" for i in range(1, 513)])
        for row, vector in zip(rows, vectors):
            w.writerow([row["window_id"]] + [f"{x:.10g}" for x in vector])
    file_info = []
    for name in ["config.json", "model.safetensors", "tokenizer.json", "vocab.txt",
                 "modules.json", "sentence_bert_config.json", "1_Pooling/config.json",
                 "2_Dense/config.json", "2_Dense/model.safetensors"]:
        p = model_path / name
        file_info.append({"path": name, "bytes": p.stat().st_size,
                          "sha256": hashlib.sha256(p.read_bytes()).hexdigest()})
    meta = {
        "model": "sentence-transformers/distiluse-base-multilingual-cased-v2",
        "revision": "03a0532331151aeb3e1d2e602ffad62bb212a38d",
        "model_source": "https://huggingface.co/sentence-transformers/distiluse-base-multilingual-cased-v2",
        "architecture": "DistilBERT -> mean token pooling -> trained Dense768to512 + Tanh",
        "normalization": "unit length after complete trained SentenceTransformer pipeline",
        "max_sequence_length": model.max_seq_length,
        "max_observed_tokenized_length": max(lengths),
        "truncated_windows": sum(x > model.max_seq_length for x in lengths),
        "window_count": len(rows), "dimensions": vectors.shape[1],
        "context_csv_md5": hashlib.md5(data_path.read_bytes()).hexdigest(),
        "encoded_input_guard": "Exact parsed UTF-8 window_id and context strings in embedding-encoded-inputs.csv; CSV byte hashes are provenance only",
        "encoded_inputs_csv_sha256": hashlib.sha256((out / "embedding-encoded-inputs.csv").read_bytes()).hexdigest(),
        "window_vector_csv_sha256": hashlib.sha256((out / "embedding-window-vectors.csv").read_bytes()).hexdigest(),
        "device": "cpu", "fresh_inference_date": "2026-12-09",
        "training": "Pretrained official model; no target-task fine-tuning",
        "compatibility": "Dense .bin is a local lossless serialization of the pinned official safetensors state for older SentenceTransformers",
        "versions": {p: importlib.metadata.version(p) for p in
                     ["torch", "transformers", "sentence-transformers", "numpy"]},
        "files": file_info,
    }
    (out / "embedding-model-metadata.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(json.dumps({k: meta[k] for k in ["window_count", "dimensions", "max_sequence_length", "truncated_windows"]}))


if __name__ == "__main__":
    main()
