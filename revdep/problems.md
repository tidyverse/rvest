# arcpullr (0.3.5)

* Email: <mailto:paul.frater@wisconsin.gov>
* GitHub mirror: <https://github.com/cran/arcpullr>

Run `revdepcheck::cloud_details(, "arcpullr")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Error ('test_layer_properties.R:3:1'): (code run outside of `test_that()`) ──
       Error in `open.connection(x, "rb")`: cannot open the connection
       Backtrace:
            ▆
         1. └─arcpullr::get_layer_legend(wi_landcover_url) at test_layer_properties.R:3:1
         2.   ├─rvest::html_nodes(...)
         3.   │ └─rvest::html_elements(...)
         4.   ├─rvest::html_nodes(xml2::read_html(legend_url), "table")
         5.   │ └─rvest::html_elements(...)
         6.   ├─xml2::read_html(legend_url)
         7.   └─xml2:::read_html.default(legend_url)
         8.     ├─base::suppressWarnings(...)
         9.     │ └─base::withCallingHandlers(...)
        10.     ├─xml2::read_xml(x, encoding = encoding, ..., as_html = TRUE, options = options)
        11.     └─xml2:::read_xml.character(...)
        12.       └─xml2:::read_xml.connection(...)
        13.         ├─base::open(x, "rb")
        14.         └─base::open.connection(x, "rb")
       
       [ FAIL 1 | WARN 1 | SKIP 0 | PASS 49 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# GetTDData (1.7.2)

* GitHub: <https://github.com/msperlin/GetTDData>
* Email: <mailto:marceloperlin@gmail.com>
* GitHub mirror: <https://github.com/cran/GetTDData>

Run `revdepcheck::cloud_details(, "GetTDData")` for more info

## Newly broken

*   checking R code for possible problems ... NOTE
     ```
     get_yield_curve: no visible global function definition for ‘%>%’
     Undefined global functions or variables:
       %>%
     ```

# gfer (0.1.12)

* GitHub: <https://github.com/Yuanchao-Xu/gfer>
* Email: <mailto:xuyuanchao37@gmail.com>
* GitHub mirror: <https://github.com/cran/gfer>

Run `revdepcheck::cloud_details(, "gfer")` for more info

## Newly broken

*   checking whether package ‘gfer’ can be installed ... ERROR
     ```
     Installation failed.
     See ‘/tmp/workdir/gfer/new/gfer.Rcheck/00install.out’ for details.
     ```

## Newly fixed

*   checking dependencies in R code ... NOTE
     ```
     Namespaces in Imports field not imported from:
       ‘googlesheets4’ ‘tidyr’
       All declared Imports should be used.
     ```

## Installation

### Devel

```
* installing *source* package ‘gfer’ ...
** this is package ‘gfer’ version ‘0.1.12’
** package ‘gfer’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** data
*** moving datasets to lazyload DB
** inst
** byte-compile and prepare package for lazy loading
Error: object ‘%>%’ is not exported by 'namespace:rvest'
Execution halted
ERROR: lazy loading failed for package ‘gfer’
* removing ‘/tmp/workdir/gfer/new/gfer.Rcheck/gfer’


```
### CRAN

```
* installing *source* package ‘gfer’ ...
** this is package ‘gfer’ version ‘0.1.12’
** package ‘gfer’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** data
*** moving datasets to lazyload DB
** inst
** byte-compile and prepare package for lazy loading
** help
*** installing help indices
** building package indices
** installing vignettes
** testing if installed package can be loaded from temporary location
** testing if installed package can be loaded from final location
** testing if installed package keeps a record of temporary installation path
* DONE (gfer)


```
# icpsrdata (0.6.1)

* GitHub: <https://github.com/fsolt/icpsrdata>
* Email: <mailto:frederick-solt@uiowa.edu>
* GitHub mirror: <https://github.com/cran/icpsrdata>

Run `revdepcheck::cloud_details(, "icpsrdata")` for more info

## Newly broken

*   checking R code for possible problems ... NOTE
     ```
     icpsr_download : <anonymous>: no visible global function definition for
       ‘submit_form’
     Undefined global functions or variables:
       submit_form
     ```

# pda (1.3.2)

* Email: <mailto:luocl3009@gmail.com>
* GitHub mirror: <https://github.com/cran/pda>

Run `revdepcheck::cloud_details(, "pda")` for more info

## Newly broken

*   checking R code for possible problems ... NOTE
     ```
     COLA.initialize: no visible global function definition for ‘%>%’
     Compute_weight: no visible global function definition for ‘%>%’
     getAD_IPW: no visible global function definition for ‘%>%’
     getAD_IPW_overlap: no visible global function definition for ‘%>%’
     get_SMD: no visible global function definition for ‘%>%’
     Undefined global functions or variables:
       %>%
     ```

# pedquant (0.2.6)

* GitHub: <https://github.com/ShichenXie/pedquant>
* Email: <mailto:xie@shichen.name>
* GitHub mirror: <https://github.com/cran/pedquant>

Run `revdepcheck::cloud_details(, "pedquant")` for more info

## Newly broken

*   checking whether package ‘pedquant’ can be installed ... ERROR
     ```
     Installation failed.
     See ‘/tmp/workdir/pedquant/new/pedquant.Rcheck/00install.out’ for details.
     ```

## Installation

### Devel

```
* installing *source* package ‘pedquant’ ...
** this is package ‘pedquant’ version ‘0.2.6’
** package ‘pedquant’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** data
*** moving datasets to lazyload DB
** inst
** byte-compile and prepare package for lazy loading
Error: object ‘%>%’ is not exported by 'namespace:rvest'
Execution halted
ERROR: lazy loading failed for package ‘pedquant’
* removing ‘/tmp/workdir/pedquant/new/pedquant.Rcheck/pedquant’


```
### CRAN

```
* installing *source* package ‘pedquant’ ...
** this is package ‘pedquant’ version ‘0.2.6’
** package ‘pedquant’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** data
*** moving datasets to lazyload DB
** inst
** byte-compile and prepare package for lazy loading
** help
*** installing help indices
*** copying figures
** building package indices
** testing if installed package can be loaded from temporary location
** testing if installed package can be loaded from final location
** testing if installed package keeps a record of temporary installation path
* DONE (pedquant)


```
# ralger (2.3.0)

* GitHub: <https://github.com/feddelegrand7/ralger>
* Email: <mailto:ihaddaden.fodeil@gmail.com>
* GitHub mirror: <https://github.com/cran/ralger>

Run `revdepcheck::cloud_details(, "ralger")` for more info

## Newly broken

*   checking whether package ‘ralger’ can be installed ... ERROR
     ```
     Installation failed.
     See ‘/tmp/workdir/ralger/new/ralger.Rcheck/00install.out’ for details.
     ```

## Installation

### Devel

```
* installing *source* package ‘ralger’ ...
** this is package ‘ralger’ version ‘2.3.0’
** package ‘ralger’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** inst
** byte-compile and prepare package for lazy loading
Error: object ‘%>%’ is not exported by 'namespace:rvest'
Execution halted
ERROR: lazy loading failed for package ‘ralger’
* removing ‘/tmp/workdir/ralger/new/ralger.Rcheck/ralger’


```
### CRAN

```
* installing *source* package ‘ralger’ ...
** this is package ‘ralger’ version ‘2.3.0’
** package ‘ralger’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** inst
** byte-compile and prepare package for lazy loading
** help
*** installing help indices
*** copying figures
** building package indices
** installing vignettes
** testing if installed package can be loaded from temporary location
** testing if installed package can be loaded from final location
** testing if installed package keeps a record of temporary installation path
* DONE (ralger)


```
# speaq (2.7.0)

* Email: <mailto:charlie_beirnaert@icloud.com>
* GitHub mirror: <https://github.com/cran/speaq>

Run `revdepcheck::cloud_details(, "speaq")` for more info

## Newly broken

*   checking whether package ‘speaq’ can be installed ... ERROR
     ```
     Installation failed.
     See ‘/tmp/workdir/speaq/new/speaq.Rcheck/00install.out’ for details.
     ```

## Newly fixed

*   checking Rd files ... NOTE
     ```
     checkRd: (-1) findRef.Rd:39: Lost braces
         39 | Vu TN, Valkenborg D, Smets K, Verwaest KA, Dommisse R, Lemi\`{e}re F, Verschoren A, Goethals B, Laukens K. (2011) An integrated workflow for robust alignment and simplified quantitative analysis of NMR spectrometry data. BMC Bioinformatics. 2011 Oct 20;12:405.
            |                                                              ^
     checkRd: (-1) hClustAlign.Rd:70: Lost braces
         70 | Vu TN, Valkenborg D, Smets K, Verwaest KA, Dommisse R, Lemi\`{e}re F, Verschoren A, Goethals B, Laukens K. (2011) An integrated workflow for robust alignment and simplified quantitative analysis of NMR spectrometry data. BMC Bioinformatics. 2011 Oct 20;12:405.
            |                                                              ^
     ```

## Installation

### Devel

```
* installing *source* package ‘speaq’ ...
** this is package ‘speaq’ version ‘2.7.0’
** package ‘speaq’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** data
*** moving datasets to lazyload DB
** inst
** byte-compile and prepare package for lazy loading
Error: object ‘html_session’ is not exported by 'namespace:rvest'
Execution halted
ERROR: lazy loading failed for package ‘speaq’
* removing ‘/tmp/workdir/speaq/new/speaq.Rcheck/speaq’


```
### CRAN

```
* installing *source* package ‘speaq’ ...
** this is package ‘speaq’ version ‘2.7.0’
** package ‘speaq’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** data
*** moving datasets to lazyload DB
** inst
** byte-compile and prepare package for lazy loading
** help
*** installing help indices
** building package indices
** installing vignettes
** testing if installed package can be loaded from temporary location
** testing if installed package can be loaded from final location
** testing if installed package keeps a record of temporary installation path
* DONE (speaq)


```
# spotifyr (2.2.5)

* GitHub: <https://github.com/charlie86/spotifyr>
* Email: <mailto:daniel.antal@dataobservatory.eu>
* GitHub mirror: <https://github.com/cran/spotifyr>

Run `revdepcheck::cloud_details(, "spotifyr")` for more info

## Newly broken

*   checking whether package ‘spotifyr’ can be installed ... ERROR
     ```
     Installation failed.
     See ‘/tmp/workdir/spotifyr/new/spotifyr.Rcheck/00install.out’ for details.
     ```

## Installation

### Devel

```
* installing *source* package ‘spotifyr’ ...
** this is package ‘spotifyr’ version ‘2.2.5’
** package ‘spotifyr’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** inst
** byte-compile and prepare package for lazy loading
Error: object ‘html_session’ is not exported by 'namespace:rvest'
Execution halted
ERROR: lazy loading failed for package ‘spotifyr’
* removing ‘/tmp/workdir/spotifyr/new/spotifyr.Rcheck/spotifyr’


```
### CRAN

```
* installing *source* package ‘spotifyr’ ...
** this is package ‘spotifyr’ version ‘2.2.5’
** package ‘spotifyr’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** inst
** byte-compile and prepare package for lazy loading
** help
*** installing help indices
*** copying figures
** building package indices
** testing if installed package can be loaded from temporary location
** testing if installed package can be loaded from final location
** testing if installed package keeps a record of temporary installation path
* DONE (spotifyr)


```
# ztype (0.1.0)

* Email: <mailto:vincent@thinkr.fr>
* GitHub mirror: <https://github.com/cran/ztype>

Run `revdepcheck::cloud_details(, "ztype")` for more info

## Newly broken

*   checking whether package ‘ztype’ can be installed ... ERROR
     ```
     Installation failed.
     See ‘/tmp/workdir/ztype/new/ztype.Rcheck/00install.out’ for details.
     ```

## Newly fixed

*   checking dependencies in R code ... NOTE
     ```
     Namespaces in Imports field not imported from:
       ‘dplyr’ ‘ggplot2’ ‘lubridate’
       All declared Imports should be used.
     ```

## Installation

### Devel

```
* installing *source* package ‘ztype’ ...
** this is package ‘ztype’ version ‘0.1.0’
** package ‘ztype’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** byte-compile and prepare package for lazy loading
Error: object ‘html_session’ is not exported by 'namespace:rvest'
Execution halted
ERROR: lazy loading failed for package ‘ztype’
* removing ‘/tmp/workdir/ztype/new/ztype.Rcheck/ztype’


```
### CRAN

```
* installing *source* package ‘ztype’ ...
** this is package ‘ztype’ version ‘0.1.0’
** package ‘ztype’ successfully unpacked and MD5 sums checked
** using staged installation
** R
** byte-compile and prepare package for lazy loading
** help
*** installing help indices
** building package indices
** testing if installed package can be loaded from temporary location
** testing if installed package can be loaded from final location
** testing if installed package keeps a record of temporary installation path
* DONE (ztype)


```
