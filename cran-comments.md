## R CMD check results

0 errors | 0 warnings | 0 notes

## revdepcheck results

We checked 261 reverse dependencies, comparing R CMD check results across CRAN and dev versions of this package.

 * We saw 3 new problems
 * We failed to check 7 packages

https://github.com/tidyverse/rvest/issues/506 describes the patches we provided to maintainers.

```json
[
  {"package": "gfer", "version": "0.1.12", "type": "install_error", "cause": "imports %>% from rvest"},
  {"package": "pedquant", "version": "0.2.6", "type": "install_error", "cause": "imports %>% from rvest"},
  {"package": "ralger", "version": "2.3.0", "type": "install_error", "cause": "imports %>% from rvest"},
  {"package": "rcatfish", "version": "1.0.5", "type": "error", "cause": "pre-existing: .onAttach fails with HTTP 403 from external URL", "newly_broken": false},
  {"package": "speaq", "version": "2.7.0", "type": "install_error", "cause": "imports html_session from rvest"},
  {"package": "spotifyr", "version": "2.2.5", "type": "install_error", "cause": "imports html_session from rvest"},
  {"package": "ztype", "version": "0.1.0", "type": "install_error", "cause": "imports html_session from rvest"},
  {"package": "GetTDData", "version": "1.7.2", "type": "note", "cause": "uses %>% without importing it"},
  {"package": "icpsrdata", "version": "0.6.1", "type": "note", "cause": "uses submit_form without importing it"},
  {"package": "pda", "version": "1.3.2", "type": "note", "cause": "uses %>% without importing it"}
]
```
