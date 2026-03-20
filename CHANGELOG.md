## 0.0.1

* Initial release of `xunfei_asr`.
* Added LFASR client APIs: file upload, URL upload, get result, and polling.
* Added result parsing utilities for converting LFASR JSON results into sentence and plain text output.
* Added structured exception hierarchy for network, parse, timeout, and task-failed scenarios.
* Added model classes with JSON serialization support.
* Added unit and property-based tests covering signer, parser, client flows, models, and exceptions.
