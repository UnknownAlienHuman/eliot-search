# PDF corpus for W7 seed tasks

Input for [S14–S16](../docs/implementation/TEST_CUTOVER.md#seed-tasks). These files are test inputs, not limits or
fixtures that any code reads at build time.

## Files

Put all six files in one directory (`$q\papers` in the [procedure](../docs/implementation/TEST_CUTOVER.md#seed-task-procedure))
and check every SHA-256 before indexing. A mismatch means the corpus is not this one: fix the corpus, do not edit
the expected results.

| File | Source | Licence | Bytes | SHA-256 |
|---|---|---|---|---|
| `2212.03533v2.pdf` | <https://arxiv.org/pdf/2212.03533v2> (Wang et al., *Text Embeddings by Weakly-Supervised Contrastive Pre-training*, 17 pages) | CC BY 4.0 | 484956 | `2963a8af050d983f287edef210a525a69b7071847978451399ccaa3ac584be70` |
| `2310.06825v1.pdf` | <https://arxiv.org/pdf/2310.06825v1> (Jiang et al., *Mistral 7B*, 9 pages) | CC BY 4.0 | 3749788 | `dfbac4e7035344b305c947481f2e7e8a02f7a24a563917eb6e47f6591d14c5ae` |
| `2302.13971v1.pdf` | <https://arxiv.org/pdf/2302.13971v1> (Touvron et al., *LLaMA: Open and Efficient Foundation Language Models*, 27 pages) | CC BY 4.0 | 726566 | `2e663675ae36ad12adb2f5a05281bac2747ecf8d23d92bedd9f937a89fee7136` |
| [`scanned-mistral-p1-2.pdf`](pdf-corpus/scanned-mistral-p1-2.pdf) | pages 1–2 of `2310.06825v1.pdf` rendered at 100 dpi into an image-only PDF (no text layer) | CC BY 4.0 (derived) | 436449 | `707114ebe353538411a5a6f1731a2233c105f710fb4dfec354c3174fc8ec0312` |
| [`encrypted-mistral-p1.pdf`](pdf-corpus/encrypted-mistral-p1.pdf) | page 1 of `2310.06825v1.pdf`, AES-256 with a user password | CC BY 4.0 (derived) | 125520 | `d2c64ae50578644cc0c4e6abada918c7cfd2480d565f697fbafd1950a7c17a4e` |
| [`malformed.pdf`](pdf-corpus/malformed.pdf) | `%PDF-1.7` header, 4096 fixed non-PDF bytes, `%%EOF`: no objects and no cross-reference table | — | 4118 | `23005896557d9eac00d6600c245f897d6fd9421f402140d2161ada8d5bd46621` |

Licences were read from the arXiv OAI-PMH records on 2026-12-07. The three papers are downloaded, not committed.
The three derived files are committed beside this page; they were made once with PyMuPDF from `2310.06825v1.pdf`
(no product or test code depends on that tool). The encrypted file's user password is `eliot-user`; ELIOT never
receives it, which is the point of S15.

## Expected results

| Task | File | Result |
|---|---|---|
| S14 | `2212.03533v2.pdf` | Page 3, "Consistency-based filter": a model trained on the 1.3B noisy pairs ranks each pair against 1 million random passages; a pair is kept only if it is in the top-k (k = 2), leaving about 270M pairs. The answer cites page 3 |
| S15 | `scanned-mistral-p1-2.pdf` | Pages 1 and 2: `pdf_page_no_text`; still found by name |
| S15 | `encrypted-mistral-p1.pdf` | Source gap `pdf_encrypted`, no artifact; still found by name |
| S16 | `malformed.pdf` | Source gap `pdf_load_failed`, or `producer_crashed` if PDFium crashes on it; the Index run exits 0 |
| — | `2310.06825v1.pdf` | Searchable; "rolling buffer cache" is on page 2 |
| — | `2302.13971v1.pdf` | Searchable; RMSNorm/SwiGLU/rotary embeddings are on page 3 |
