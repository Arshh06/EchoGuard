# EchoScan implementation

## Input and review

EchoScan accepts typed text, system Paste, Photos selections and Files selections. Successful imports replace the editor contents for review. Failed or cancelled imports keep the current text. The app requests neither broad photo-library permission nor camera access. Apple's file providers may need to download an item that is not already on the device. Recognition and assessment run locally once the app can read the input.

The scan worker is an actor. It reads security-scoped files in bounded chunks and releases access on exit. A Photos file transfer is read during the system's temporary-file callback. EchoGuard creates no persistent copy. Supported inputs are single-frame formats ImageIO can decode, PDFs, and plain text in UTF-8 or BOM-marked UTF-16. The limits are 20 MiB per file, 12 PDF pages and 24,000 UTF-16 text units. Images are downsampled to a 2,800-pixel maximum dimension before Vision recognition. PDFKit extracts selectable text first. A page without selectable text is rendered for Vision OCR. If any pages yield no text, EchoScan tells the user to check for missing content. Pages with a selectable text layer do not receive a second OCR pass, including mixed text and images on the same page.

Cancellation is checked around provider operations, reads, recognition requests, PDF pages and analysis. A system provider, PDFKit call or Vision request may finish its current operation after cancellation. A cancelled job cannot replace the editor text or open a report.

## Assessment

The engine removes invisible Unicode format controls, normalises to NFC and matches English phrase patterns case-insensitively. It evaluates a limited preceding negation context, suppresses duplicate category weights and retains up to five matched spans per indicator. Results highlight the matched spans in the normalised text and also list them beside their explanations. NaturalLanguage tokenisation distinguishes short input from ordinary messages when no warning or web address is found.

Foundation detects web addresses. The engine uses URL components to assess destinations and looks for observable traits such as explicit HTTP, user information, numeric hosts, internationalised hostnames, uncommon ports, encoding and known shorteners. Results show up to 30 distinct web addresses and flag additional addresses as omitted. Link analysis does not open links, expand redirects, query reputation or contact a server. A link feature, on its own, may be legitimate.

Rule weights contribute once per category. Two through six points produce caution, and seven or more produce high observed risk. Short messages without detected links or indicators can be insufficient. Other messages without indicators are low observed risk. Points are internal and uncalibrated. Pattern coverage is heuristic and has not been evaluated against a labelled corpus. English wording, OCR inaccuracies, unusual URL syntax and text outside the import limits can affect what is detected.

The result maps indicators to protective actions and opens scan-specific EchoAid guidance. The evidence is explanatory context for the user. EchoGuard does not persist inputs or reports, log their contents, or copy them to the clipboard. Clear removes the input and report from the scan screen.

## Local classifier boundary

`LocalScamClassifier` is an async, local-only contract for a future adapter that returns a label and a model revision. No adapter is registered. A future model requires provenance, licence review, leakage controls and held-out evaluation before adoption. Any method for combining model output with rules should be evaluated before it changes a user-facing assessment. See [model evaluation](MODEL_EVALUATION.md).
