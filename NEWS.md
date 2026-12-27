# rvest (development version)

* `html_table()` and `html_table2()` no longer add rows or columns from nested tables to the outer table (@greglum, #508).
* `html_table()` and `html_table2()` now count empty rows covered by a rowspan so later cells stay in the right columns (@greglum, #508).

# rvest 1.1.0

## Lifecycle changes

* Functions deprecated in rvest 1.0.0 have been removed: `set_values()`, `submit_form()`, `xml_tag()`, `xml_node()`, `xml_nodes()`, `back()`, `forward()`, `jump_to()`, `follow_link()`, `html_session()`, `guess_encoding()`, and `repair_encoding()`.
* rvest no longer re-exports the magrittr pipe (`%>%`); we recommend using the base pipe (`|>`) instead. If you still need `%>%`, load magrittr yourself.
* httr is now a suggested package rather than a dependency; it's only needed for `session()`, `session_submit()`, `html_form_submit()`, and `google_form()`. If you use `status_code()`, `headers()`, or `cookies()` with a session, you now need to load httr yourself.

## New features

* New `html_table2()` is like `html_table()` but uses `html_text2()` to extract cell text, so `<br>` elements become newlines and cell text more closely resembles how it appears in a browser (#361).
* `read_html()` can now read an httr2 response directly (#406).

## Live scraping

`read_html_live()` and `LiveHTML` are no longer experimental, and this release includes many improvements to live scraping:

* New `LiveHTML$close()` method closes the browser tab used by the session. Additionally `LiveHTML` reopens the current page with the same settings if its browser session closes, rather than respawning a blank session or erroring.
* New `LiveHTML$download()` method clicks an element that triggers a download, waits for it to complete, and returns the path to the downloaded file (#437).
* `LiveHTML$html_elements()` (and hence `html_elements()`, `html_element()`, and `html_table()` on a `LiveHTML` object) is now much faster because it takes a single snapshot of the page rather than fetching each element individually. Returned elements are now connected to the rest of the page, so functions like `xml2::xml_parent()` work. CSS selectors are now evaluated by selectr, just like for `read_html()`, rather than by the browser. Selecting `<html>`, `<head>`, or `<body>` now returns the correct nodes, so printing shows `<head>` and `<body>` rather than their children (#396). It also correctly handles `xpath` expressions containing single quotes (#435).
* `LiveHTML` interaction methods (`$click()`, `$press()`, `$scroll_into_view()`, `$select()`, and `$type()`) gain a `timeout` argument controlling how long to wait for the element to appear (previously this was always 5 seconds), and they now wait more efficiently, error immediately on invalid CSS selectors, and use the first element when a selector matches more than one. `$click()` also gains a `method` argument: `method = "js"` fires a JavaScript click event that works on hidden elements, and clicking an element that isn't clickable with the mouse now gives an informative error (#431).
* New `LiveHTML$screenshot()`, `LiveHTML$save_pdf()`, and `LiveHTML$save_html()` methods save the current state of a page as an image, a PDF, or a static HTML file.
* `LiveHTML$scroll_by()` now scrolls the page, rather than whatever element happens to be in the top-left corner of the viewport.
* New `LiveHTML$select()` method selects options from a `<select>` dropdown, either by value or by visible text (#411).
* `LiveHTML$type()` gains a `clear` argument to delete any existing text before typing.
* New `LiveHTML$wait_for()` method waits for an element to appear on the page, which is useful when a page renders content with JavaScript after the initial load (#428).
* `read_html_live()` now errors immediately if the page fails to load (e.g. the domain doesn't exist) instead of hanging.
* `read_html_live()` gains `mode` and `view` arguments to optionally run Chrome with a visible window or with a mobile viewport, and headless mode now defaults to `--headless=new` (#407, #438). It shares a single browser across all sessions (one per `mode`), so repeated calls no longer pay the cost of launching Chrome each time. Use the new `browser` argument to supply your own browser instead. It gains a `timeout` argument to control how long to wait for the initial page load, which is useful with slow proxies (#427). 
* `read_html_live()` now hides common tells of an automated browser (e.g. `navigator.webdriver` and the `HeadlessChrome` user agent), making it less likely to be blocked by bot detection (#407).

## Minor improvements and bug fixes

* `html_form()` now defaults a missing `action` attribute to the URL of the document, following the HTML5 spec, so forms without an `action` can be submitted (#319).
* `html_form_submit()` now only submits checked checkboxes and radio buttons (not all of them), and `html_form_set()` now sets the checked state of checkbox and radio button fields instead of their values (#316).
* `html_form_submit()` once again supports file uploads: file fields set to `httr::upload_file()` objects are no longer mangled into strings (#320).
* `html_form_submit()` and `session_submit()` now accept `submit = FALSE` to submit a form without including any button (#439).
* `html_table()` now always warns when `fill` is supplied; previously `fill = TRUE` was silently accepted, so many packages never saw the deprecation.
* `html_text2()` is now more faithful to how text appears in a browser: it converts `<br>` to a line break even when nested inside an inline element like `<span>` (#351), no longer drops spaces between inline elements when the space is in a separate element (e.g. `<span>a</span><span> </span><span>b</span>`) (#372), and no longer includes the text of HTML comments.

# rvest 1.0.5

* Fixes `LiveHTML` objects returning 'could not find node with given id' errors if a page navigation occurred after a `$click()` event (#405).

* New example vignette displays the same starwars data but rendered dynamically using JS, so you need to use `read_html_live()` to get the data.

# rvest 1.0.4

* New `read_html_live()` reads HTML into a real, live, HTML browser, meaning 
  that you can scrape HTML generated by javascript. It returns a `LiveHTML`
  object which you can also use to simulate user interactions with the page,
  like clicking, typing, and scrolling (#245).

* `html_table()` discards rows without cells (@epiben, #360).

# rvest 1.0.3

* Re-document to fix HTML issues in `.Rd`.

# rvest 1.0.2

* Fixes for CRAN

* `html_table()` converts empty tables to empty tibbles (@epiben, #327).

# rvest 1.0.1

* `html_table()` correctly handles tables with cells that contain blank values 
  for `rowspan` and/or `colspan`, so that e.g. `<td rowspan="">` is parsed as 
  `<td rowspan=1>` (@epiben, #323).

* Fix broken example

# rvest 1.0.0

## New features

* New `html_text2()` provides a more natural rendering of HTML nodes into text,
  converting `<br>` into "\n", and removing non-significant whitespace (#175). 
  By default, it also converts `&nbsp;` into regular spaces, which you can 
  suppress with `preserve_nbsp = TRUE` (#284).

* `html_table()` has been re-written from scratch to more closely mimic the
  algorithm that browsers use for parsing tables. This should mean that there
  are far fewer tables for which it fails to produce some output (#63, #204,
  #215). The `fill` argument has been deprecated since it is no longer needed.
  `html_table()` now returns a tibble rather than a data frame to be compatible
  with the rest of the tidyverse (#199). Its performance has been considerably
  improved (#237). It also gains a `na.strings` argument to control what values 
  are converted to `NA` (#107), and a `convert` argument to control whether to
  run the conversion (#311).

* New `html_form_submit()` allows you to submit a form directly, without 
  needing to create a session (#300).

* rvest is now licensed as MIT (#287).

## API changes

Since this is the 1.0.0 release, I included a large number of API changes to make rvest more compatible with current tidyverse conventions. Older functions have been deprecated, so existing code will continue to work (albeit with a few new warnings).

* rvest now imports xml2 rather than depending on it. This is cleaner because
  it avoids attaching all the xml2 functions that you're less likely to use.
  To reduce the change of breakages, rvest re-exports xml2 functions 
  `read_html()` and `url_absolute()`, but your code may now need an explicit
  `library(xml2)`.

* `html_form()` now returns an object with class `rvest_form` (instead of form).
   Fields within a form now have class `rvest_field`, instead of a
  variety of classes that were lacking the `rvest_` prefix. All functions for
  working with forms have a common `html_form_` prefix: `set_values()` became
  `html_form_set()`. `submit_form()` was renamed to `session_submit()` because
  it returns a session.

* `html_node()` and `html_nodes()` have been superseded in favor of
  `html_element()`  and `html_elements()` since they (almost) always return 
  elements, not nodes (#298). 

* `html_session()` is now `session()` and returns an object of class 
  `rvest_session` (instead of `session`). All functions that work with session
  objects now have a common `session_` prefix. 

* Long deprecated `html()`, `html_tag()`, `xml()` functions have been removed. 

* `minimal_html()` (which doesn't appear to be used by any other package)
  has had its arguments flipped to make it more intuitive.

* `guess_encoding()` has been renamed to `html_encoding_guess()` to avoid
  a clash with `stringr::guess_encoding()` (#209). `repair_encoding()` has 
  been deprecated because it doesn't appear to work.

* `pluck()` is no longer exported to avoid a clash with `purrr::pluck()`; 
  if you need it use `purrr::map_chr()` and friends instead (#209).

* `xml_tag()`, `xml_node()`, and `xml_nodes()` have been formally deprecated
  in favor of their `html_` equivalents.

## Minor improvements and bug fixes

* The "harvesting the web" vignette has been rewritten to focus more on basics 
  rvest, eliminating the screenshots to keep the installed package as svelte as 
  possible. It's also been renamed to `vignette("rvest")` since it's the 
  vignette that you should read first.

* The SelectorGadget vignette is now a web-only article,
  <https://rvest.tidyverse.org/articles/articles/selectorgadget.html>,
  so we can be more generous with screenshots since they're no longer bundled 
  with every install of the package. Together with the rewrite of the other
  vignette, this means that rvest is now ~90 Kb instead of ~1.1 Mb.

* All uses of IMDB have been eliminated since the site explicitly prohibits
  scraping (#195).

* `session_submit()` errors if `form` doesn't have a `url` (#288).

* New `session_forward()` function to complement `session_back()`.
  It now allows you to pick the submission button by position (#156). 
  The `...` argument is deprecated; please use `config` instead.

* `html_form_set()` can now accept character vectors allowing you to select
  multiple checkboxes in a set or select multiple values from a multi-`<select>`
  (#127, with help from @juba). It also uses dynamic dots so that you can use 
  `!!!` if you have a list of values (#189).

# rvest 0.3.6

* Remove failing example

# rvest 0.3.5

* Use web archive to fix broken example.

# rvest 0.3.4

* Remove unneeded `read_xml.response()` method (#242).

# rvest 0.3.3

* Fix `R CMD check` failure

* `submit_request()` now checks for empty form-field-types to select the
   correct submit fields (@rentrop, #159)

# rvest 0.3.2

* Fixes to `follow_link()` and `back()` to correctly manage session history.

* If you're using xml2 1.0.0, `html_node()` will now return a "missing node".

* Parse rowspans and colspans effectively by filling using repetition from 
  left to right (for colspan) and top to bottom (rowspan) (#111)

* Updated a few examples and demos where the website structure has
  changed.

* Made compatible with both xml2 0.1.2 and 1.0.0.

# rvest 0.3.1

* Fix invalid link for SSA example.

* Parse `<options>` that don't have value attribute (#85).

* Remove all remaining uses of `html()` in favor of `read_html()` 
  (@jimhester, #113).

# rvest 0.3.0

* rvest has been rewritten to take advantage of the new xml2 package. xml2 
  provides a fresh binding to libxml2, avoiding many of the work-arounds 
  previously needed for the XML package. Now rvest depends on the xml2 
  package, so all the xml functions are available, and rvest adds a thin 
  wrapper for html. 
  
* A number of functions have change names. The old versions still work,
  but are deprecated and will be removed in rvest 0.4.0.
  
  * `html_tag()` -> `html_name()`
  * `html()` -> `read_html()`

* `html_node()` now throws an error if there are no matches, and a warning
  if there's more than one match. I think this should make it more likely to
  fail clearly when the structure of the page changes.

* `xml_structure()` has been moved to xml2. New `html_structure()` (also in 
  xml2) highlights id and class attributes (#78).

* `submit_form()` now works with forms that use GET (#66).

* `submit_request()` (and hence `submit_form()`) is now case-insensitive, 
  and so will find `<input type=SUBMIT>` as well as`<input type="submit">`.
  
* `submit_request()` (and hence `submit_form()`) recognizes forms with 
  `<input type="image">` as a valid form submission button.
  
# rvest 0.2.0

## New features

* `html()` and `xml()` pass `...` on to `httr::GET()` so you can more
  finely control the request (#48).

* Add xml support: parse with `xml()`, then work with using `xml_node()`,
  `xml_attr()`, `xml_attrs()`, `xml_text()` and `xml_tag()` (#24).

* `xml_structure()`: new function that displays the structure (i.e. tag
  and attribute names) of a xml/html object (#10).

## Bug fixes

* `follow_link()` now accepts css and xpath selectors. (#38, #41, #42)

* `html()` does a better job of dealing with encodings (passing the
  problem on to `XML::parseHTML()`) instead of trying to do it itself 
  (#25, #50).

* `html_attr()` returns default value when input is NULL (#49)

* Add missing `html_node()` method for session.

* `html_nodes()` now returns an empty list if no elements are found (#31).

* `submit_form()` converts relative paths to absolute URLs (#52).
  It also deals better with 0-length inputs (#29).
