# Guess faulty character encoding

`html_encoding_guess()` helps you handle web pages that declare an
incorrect encoding. Use `html_encoding_guess()` to generate a list of
possible encodings, then try each out by using `encoding` argument of
[`read_html()`](https://rvest.tidyverse.org/dev/reference/read_html.md).

## Usage

``` r
html_encoding_guess(x)
```

## Arguments

- x:

  A character vector.

## Examples

``` r
# A file with bad encoding included in the package
path <- system.file("html-ex", "bad-encoding.html", package = "rvest")
x <- read_html(path)
x |> html_elements("p") |> html_text()
#> [1] "�migr� cause c�l�bre d�j� vu."

html_encoding_guess(x)
#>     encoding language confidence
#> 1      UTF-8                1.00
#> 2 ISO-8859-1       no       0.24
#> 3 ISO-8859-2       ro       0.16
#> 4   UTF-16BE                0.10
#> 5   UTF-16LE                0.10
#> 6  Shift_JIS       ja       0.10
#> 7 ISO-8859-9       tr       0.09
#> 8 IBM424_ltr       he       0.01
# Two valid encodings, only one of which is correct
read_html(path, encoding = "ISO-8859-1") |> html_elements("p") |> html_text()
#> [1] "Émigré cause célèbre déjà vu."
read_html(path, encoding = "ISO-8859-2") |> html_elements("p") |> html_text()
#> [1] "Émigré cause célčbre déjŕ vu."
```
