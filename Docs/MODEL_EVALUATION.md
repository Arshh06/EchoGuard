# Model evaluation

EchoScan uses deterministic heuristic rules and includes a local classifier adapter contract. No ML model is bundled or invoked. Core ML integration requires a legally usable dataset, documented provenance, reproducible preprocessing, leakage controls, held-out evaluation and real metrics. A model must pass those checks before being bundled. See [EchoScan implementation](ECHOSCAN.md).

## Reproducible baseline

Run `./Tools/Train-ScamClassifier.ps1 -Dataset <csv> -Provenance <json> -OutputDirectory .ml-work` with a reviewed, redacted dataset. CSV columns are `text`, `label` (exactly `legitimate` or `scam`) and `group`. Assign the same group to a campaign, source thread and near-duplicate family. Provenance requires `source`, `license`, `revision`, `groupingMethod` and `consentAndRedaction`. The script rejects exact normalised duplicates and assigns whole groups to deterministic train or holdout splits. Review geographic, temporal and label coverage separately.

The script fits a Laplace-smoothed multinomial Naive Bayes baseline and emits confusion counts, accuracy, precision when defined, recall and research parameters. Keep the dataset and outputs outside version control. Research weights may expose vocabulary from the source data. The JSON output is a baseline artifact for evaluation, not a Core ML model.

No reviewed labelled corpus was supplied, so training, holdout metrics and Core ML conversion remain pending. Obtain a suitable corpus, review split leakage and benchmark the heuristic baseline, then build a reproducible Core ML conversion with tokenizer parity. Validate model outputs against held-out predictions before exposing a local classifier adapter in the app.
