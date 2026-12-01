# Interact with a live web page

You construct an LiveHTML object with
[`read_html_live()`](https://rvest.tidyverse.org/dev/reference/read_html_live.md)
and then interact, like you're a human, using the methods described
below. When debugging a scraping script it is particularly useful to use
`$view()`, which will open a live preview of the site, and you can
actually see each of the operations performed on the real site.

rvest provides relatively simple methods for scrolling, typing, and
clicking. For richer interaction, you probably want to use a package
that exposes a more powerful user interface, like
[selendir](https://ashbythorpe.github.io/selenider/).

## Public fields

- `session`:

  Underlying chromote session object. For expert use only.

## Methods

### Public methods

- [`LiveHTML$new()`](#method-LiveHTML-initialize)

- [`LiveHTML$print()`](#method-LiveHTML-print)

- [`LiveHTML$close()`](#method-LiveHTML-close)

- [`LiveHTML$view()`](#method-LiveHTML-view)

- [`LiveHTML$html_elements()`](#method-LiveHTML-html_elements)

- [`LiveHTML$wait_for()`](#method-LiveHTML-wait_for)

- [`LiveHTML$click()`](#method-LiveHTML-click)

- [`LiveHTML$download()`](#method-LiveHTML-download)

- [`LiveHTML$screenshot()`](#method-LiveHTML-screenshot)

- [`LiveHTML$save_pdf()`](#method-LiveHTML-save_pdf)

- [`LiveHTML$save_html()`](#method-LiveHTML-save_html)

- [`LiveHTML$get_scroll_position()`](#method-LiveHTML-get_scroll_position)

- [`LiveHTML$scroll_into_view()`](#method-LiveHTML-scroll_into_view)

- [`LiveHTML$scroll_to()`](#method-LiveHTML-scroll_to)

- [`LiveHTML$scroll_by()`](#method-LiveHTML-scroll_by)

- [`LiveHTML$type()`](#method-LiveHTML-type)

- [`LiveHTML$select()`](#method-LiveHTML-select)

- [`LiveHTML$press()`](#method-LiveHTML-press)

- [`LiveHTML$clone()`](#method-LiveHTML-clone)

------------------------------------------------------------------------

### `LiveHTML$new()`

initialize the object

#### Usage

    LiveHTML$new(
      url,
      mode = c("headless", "visible"),
      view = c("desktop", "mobile"),
      browser = NULL,
      timeout = 10,
      error = caller_env()
    )

#### Arguments

- `url`:

  URL to page.

- `mode, view, browser`:

  As described in
  [`read_html_live()`](https://rvest.tidyverse.org/dev/reference/read_html_live.md).

- `timeout`:

  Number of seconds to wait for the page to load.

- `error`:

  Execution environment used for error messages.

------------------------------------------------------------------------

### `LiveHTML$print()`

Called when [`print()`](https://rdrr.io/r/base/print.html)ed

#### Usage

    LiveHTML$print(...)

#### Arguments

- `...`:

  Ignored

------------------------------------------------------------------------

### `LiveHTML$close()`

Close the browser tab used by this session. You can't use the object
after closing it.

#### Usage

    LiveHTML$close()

------------------------------------------------------------------------

### `LiveHTML$view()`

Display a live view of the site

#### Usage

    LiveHTML$view()

------------------------------------------------------------------------

### `LiveHTML$html_elements()`

Extract HTML elements from the current page.

#### Usage

    LiveHTML$html_elements(css, xpath)

#### Arguments

- `css, xpath`:

  CSS selector or xpath expression.

------------------------------------------------------------------------

### `LiveHTML$wait_for()`

Wait for an element to appear on the page. Useful when a page renders
content with JavaScript after the initial page load.

#### Usage

    LiveHTML$wait_for(css, timeout = 5)

#### Arguments

- `css`:

  CSS selector.

- `timeout`:

  Maximum number of seconds to wait before erroring.

------------------------------------------------------------------------

### `LiveHTML$click()`

Simulate a click on an HTML element.

#### Usage

    LiveHTML$click(css, n_clicks = 1, method = c("mouse", "js"), timeout = 5)

#### Arguments

- `css`:

  CSS selector.

- `n_clicks`:

  Number of clicks

- `method`:

  Click method. `"mouse"` simulates a real mouse click and requires the
  element to be visible on the page. `"js"` calls JavaScript's
  `element.click()` directly, which works even for hidden or off-screen
  elements, but only fires the `click` event (no `mousedown`, `mouseup`,
  or hover events).

- `timeout`:

  Maximum number of seconds to wait for the element to appear.

------------------------------------------------------------------------

### `LiveHTML$download()`

Click on an element that triggers a download, and wait for the download
to complete.

#### Usage

    LiveHTML$download(css, dir = tempdir(), timeout = 30)

#### Arguments

- `css`:

  CSS selector.

- `dir`:

  Directory to save the file in. Will be created if needed.

- `timeout`:

  Maximum number of seconds to wait for the element to appear and then
  for the download to complete.

#### Returns

The path to the downloaded file, invisibly. The file name is determined
by the server.

------------------------------------------------------------------------

### `LiveHTML$screenshot()`

Save a screenshot of the page or of a single element.

#### Usage

    LiveHTML$screenshot(path, css = "html")

#### Arguments

- `path`:

  Path to save the image to. The format is determined by the extension,
  which must be `.png`, `.jpeg`/`.jpg`, or `.webp`.

- `css`:

  CSS selector giving the element to capture. The default, `"html"`,
  captures the full scrollable page. Use `NULL` to capture only the part
  of the page that is currently visible.

#### Returns

`path`, invisibly.

------------------------------------------------------------------------

### `LiveHTML$save_pdf()`

Save the page as a PDF, as if printed from the browser.

#### Usage

    LiveHTML$save_pdf(path, paper = c("letter", "a4"))

#### Arguments

- `path`:

  Path to save the PDF to.

- `paper`:

  Paper size: either `"letter"`, `"a4"`, or a numeric vector giving the
  width and height in inches.

#### Returns

`path`, invisibly.

------------------------------------------------------------------------

### `LiveHTML$save_html()`

Save the current state of the page as an HTML file.

This is a static render of the page: it captures the DOM as it is right
now, but removes all `<script>` elements so that the page doesn't
re-render or change when you open it. Other resources (like images and
stylesheets) are not saved, so the file needs internet access to display
correctly.

#### Usage

    LiveHTML$save_html(path, base = TRUE)

#### Arguments

- `path`:

  Path to save the HTML to.

- `base`:

  If `TRUE`, adds a `<base>` element pointing to the current URL so that
  relative links, images, and stylesheets continue to work from the
  saved file. Ignored if the page already has a `<base>`.

#### Returns

`path`, invisibly.

------------------------------------------------------------------------

### `LiveHTML$get_scroll_position()`

Get the current scroll position.

#### Usage

    LiveHTML$get_scroll_position()

------------------------------------------------------------------------

### `LiveHTML$scroll_into_view()`

Scroll selected element into view.

#### Usage

    LiveHTML$scroll_into_view(css, timeout = 5)

#### Arguments

- `css`:

  CSS selector.

- `timeout`:

  Maximum number of seconds to wait for the element to appear.

------------------------------------------------------------------------

### `LiveHTML$scroll_to()`

Scroll to specified location

#### Usage

    LiveHTML$scroll_to(top = 0, left = 0)

#### Arguments

- `top, left`:

  Number of pixels from top/left respectively.

------------------------------------------------------------------------

### `LiveHTML$scroll_by()`

Scroll by the specified amount

#### Usage

    LiveHTML$scroll_by(top = 0, left = 0)

#### Arguments

- `top, left`:

  Number of pixels to scroll up/down and left/right respectively.

------------------------------------------------------------------------

### `LiveHTML$type()`

Type text in the selected element

#### Usage

    LiveHTML$type(css, text, clear = FALSE, timeout = 5)

#### Arguments

- `css`:

  CSS selector.

- `text`:

  A single string containing the text to type.

- `clear`:

  If `TRUE`, delete any existing text in the element before typing. If
  `FALSE`, the default, the text is added at the cursor.

- `timeout`:

  Maximum number of seconds to wait for the element to appear.

------------------------------------------------------------------------

### `LiveHTML$select()`

Select an option in a `<select>` element.

#### Usage

    LiveHTML$select(css, value, text, timeout = 5)

#### Arguments

- `css`:

  CSS selector.

- `value, text`:

  A single string giving the value or the visible text of the option to
  select. Supply exactly one.

- `timeout`:

  Maximum number of seconds to wait for the element to appear.

------------------------------------------------------------------------

### `LiveHTML$press()`

Simulate pressing a single key (including special keys).

#### Usage

    LiveHTML$press(css, key_code, modifiers = character(), timeout = 5)

#### Arguments

- `css`:

  CSS selector.

- `key_code`:

  Name of key. You can see a complete list of known keys at
  <https://pptr.dev/api/puppeteer.keyinput>.

- `modifiers`:

  A character vector of modifiers. Must be one or more of `"Shift`,
  `"Control"`, `"Alt"`, or `"Meta"`.

- `timeout`:

  Maximum number of seconds to wait for the element to appear.

------------------------------------------------------------------------

### `LiveHTML$clone()`

The objects of this class are cloneable with this method.

#### Usage

    LiveHTML$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r
if (FALSE) { # \dontrun{
# To retrieve data for this paginated site, we need to repeatedly push
# the "Load More" button
sess <- read_html_live("https://www.bodybuilding.com/exercises/finder")
sess$view()

sess |> html_elements(".ExResult-row") |> length()
sess$click(".ExLoadMore-btn")
sess |> html_elements(".ExResult-row") |> length()
sess$click(".ExLoadMore-btn")
sess |> html_elements(".ExResult-row") |> length()
} # }
```
