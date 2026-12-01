#' Live web scraping (with chromote)
#'
#' @description
#'
#' [read_html()] operates on the HTML source code downloaded from the server.
#' This works for most websites but can fail if the site uses javascript to
#' generate the HTML. `read_html_live()` provides an alternative interface
#' that runs a live web browser (Chrome) in the background. This allows you to
#' access elements of the HTML page that are generated dynamically by javascript
#' and to interact with the live page by clicking on buttons or typing in
#' forms.
#'
#' `read_html_live()` requires Chrome to be installed and is considerably
#' slower and more resource intensive than [read_html()], so we recommend
#' using `read_html()` by default and only switching to `read_html_live()` if
#' the data you want isn't present in the static HTML, or you need to
#' interact with the page (e.g. clicking buttons or filling in forms).
#'
#' Behind the scenes, this function uses the
#' [chromote](https://rstudio.github.io/chromote/) package, which requires that
#' you have a copy of [Google Chrome](https://www.google.com/chrome/) installed
#' on your machine.
#'
#' @return `read_html_live()` returns an R6 [LiveHTML] object. You can interact
#'   with this object using the usual rvest functions, or call its methods,
#'   like `$click()`, `$scroll_to()`, and `$type()` to interact with the live
#'   page like a human would.
#' @param url Website url to read from.
#' @param timeout Number of seconds to wait for the page to finish loading.
#'   You may need to increase this if you're using a slow proxy.
#' @param mode Either `"headless"` (the default) to run Chrome without a
#'   visible window, or `"visible"` to open a browser window, which can be
#'   useful when debugging a scraping script.
#' @param view Either `"desktop"` (the default) or `"mobile"`, controlling
#'   the viewport size that the page is rendered with.
#' @param browser An existing [chromote::Chromote] browser object to use.
#'   By default, all sessions share a single browser (per `mode`) that
#'   is launched on first use and closed when the package is unloaded; each
#'   session gets its own tab. Supply your own browser if you need full
#'   control over its lifecycle.
#' @export
#' @examples
#' \dontrun{
#' # When we retrieve the raw HTML for this site, it doesn't contain the
#' # data we're interested in:
#' static <- read_html("https://www.forbes.com/top-colleges/")
#' static |> html_element("table")
#'
#' # Instead, we need to run the site in a real web browser, causing it to
#' # download a JSON file and then dynamically generate the html:
#' dynamic <- read_html_live("https://www.forbes.com/top-colleges/")
#' # You may need to click the cookie consent banner if it appears
#' dynamic$view()
#'
#' # Now we can find the table
#' dynamic |> html_element("table")
#'
#' # And extract data from it
#' dynamic |>
#'   html_element("table") |>
#'   html_table()
#' }
read_html_live <- function(
  url,
  mode = c("headless", "visible"),
  view = c("desktop", "mobile"),
  browser = NULL,
  timeout = 10
) {
  check_installed("chromote", version = "0.5.0")
  check_string(url, allow_empty = FALSE)
  check_number_decimal(timeout, min = 0)
  LiveHTML$new(
    url,
    mode = mode,
    view = view,
    browser = browser,
    timeout = timeout,
    error = current_env()
  )
}

#' Interact with a live web page
#'
#' @description
#'
#' You construct an LiveHTML object with [read_html_live()] and then interact,
#' like you're a human, using the methods described below. When debugging a
#' scraping script it is particularly useful to use `$view()`, which will open
#' a live preview of the site, and you can actually see each of the operations
#' performed on the real site.
#'
#' rvest provides relatively simple methods for scrolling, typing, and
#' clicking. For richer interaction, you probably want to use a package
#' that exposes a more powerful user interface, like
#' [selendir](https://ashbythorpe.github.io/selenider/).
#'
#' @export
#' @examples
#' \dontrun{
#' # To retrieve data for this paginated site, we need to repeatedly push
#' # the "Load More" button
#' sess <- read_html_live("https://www.bodybuilding.com/exercises/finder")
#' sess$view()
#'
#' sess |> html_elements(".ExResult-row") |> length()
#' sess$click(".ExLoadMore-btn")
#' sess |> html_elements(".ExResult-row") |> length()
#' sess$click(".ExLoadMore-btn")
#' sess |> html_elements(".ExResult-row") |> length()
#' }
LiveHTML <- R6::R6Class(
  "LiveHTML",
  public = list(
    #' @field session Underlying chromote session object. For expert use only.
    session = NULL,

    #' @description initialize the object
    #' @param url URL to page.
    #' @param mode,view,browser As described in [read_html_live()].
    #' @param timeout Number of seconds to wait for the page to load.
    #' @param error Execution environment used for error messages.
    initialize = function(
      url,
      mode = c("headless", "visible"),
      view = c("desktop", "mobile"),
      browser = NULL,
      timeout = 10,
      error = caller_env()
    ) {
      check_installed("chromote", version = "0.5.0")
      private$settings <- list(
        mode = arg_match(mode, error_call = error),
        view = arg_match(view, error_call = error),
        browser = browser,
        timeout = timeout
      )

      private$open(url, error = error)
    },

    #' @description Called when `print()`ed
    #' @param ... Ignored
    print = function(...) {
      if (private$closed) {
        cli::cat_line("<LiveHTML> (closed)")
        return(invisible(self))
      }
      print(self$html_elements("html > *"))
      invisible(self)
    },

    #' @description Close the browser tab used by this session. You can't use
    #'   the object after closing it.
    close = function() {
      if (!private$closed) {
        private$closed <- TRUE
        try(self$session$close(), silent = TRUE)
      }
      invisible(self)
    },

    #' @description
    #' Display a live view of the site
    view = function() {
      private$check_active()
      self$session$view()
      invisible(self)
    },

    #' @description
    #' Extract HTML elements from the current page.
    #' @param css,xpath CSS selector or xpath expression.
    html_elements = function(css, xpath) {
      private$check_active()
      check_exclusive(css, xpath)
      if (!missing(css)) {
        # Unlike `.//`, this can also match the root <html> element
        check_string(css)
        xpath <- selectr::css_to_xpath(css, prefix = "descendant-or-self::")
      }
      xml2::xml_find_all(private$snapshot(), xpath)
    },

    #' @description Wait for an element to appear on the page.
    #'   Useful when a page renders content with JavaScript after the initial
    #'   page load.
    #' @param css CSS selector.
    #' @param timeout Maximum number of seconds to wait before erroring.
    wait_for = function(css, timeout = 5) {
      private$check_active()
      private$wait_for_selector(css, timeout = timeout)
      invisible(self)
    },

    #' @description Simulate a click on an HTML element.
    #' @param css CSS selector.
    #' @param n_clicks Number of clicks
    #' @param timeout Maximum number of seconds to wait for the element to
    #'   appear.
    #' @param method Click method. `"mouse"` simulates a real mouse click and
    #'   requires the element to be visible on the page. `"js"` calls
    #'   JavaScript's `element.click()` directly, which works even for hidden
    #'   or off-screen elements, but only fires the `click` event (no
    #'   `mousedown`, `mouseup`, or hover events).
    click = function(
      css,
      n_clicks = 1,
      method = c("mouse", "js"),
      timeout = 5
    ) {
      private$check_active()
      check_number_whole(n_clicks, min = 1)
      method <- arg_match(method)

      node <- private$wait_for_selector(css, timeout)

      if (method == "js") {
        if (n_clicks != 1) {
          cli::cli_abort(
            "{.arg n_clicks} is not supported when {.code method = 'js'}."
          )
        }
        private$call_node_method(node, ".click()")
        return(invisible(self))
      }

      # Implementation based on puppeteer as described in
      # https://medium.com/@aslushnikov/automating-clicks-in-chromium-a50e7f01d3fb
      # With code from https://github.com/puppeteer/puppeteer/blob/b53de4e0942e93c/packages/puppeteer-core/src/cdp/Input.ts#L431-L459

      # Quad = location of four corners (x1, y1, x2, y2, x3, y3, x4, y4)
      # Relative to viewport
      quads <- tryCatch(
        {
          self$session$DOM$scrollIntoViewIfNeeded(node)
          self$session$DOM$getBoxModel(node)
        },
        error = function(cnd) {
          cli::cli_abort(
            c(
              "Element {.str {css}} can't be clicked with the mouse.",
              i = "It may be hidden or zero-sized.",
              i = "Try {.code method = 'js'} to fire a JavaScript click event instead."
            ),
            parent = cnd,
            class = "rvest_error_not_clickable"
          )
        }
      )
      content_quad <- as.numeric(quads$model$content)
      center_x <- mean(content_quad[c(1, 3, 5, 7)])
      center_y <- mean(content_quad[c(2, 4, 6, 8)])

      # https://chromedevtools.github.io/devtools-protocol/1-3/Input/#method-dispatchMouseEvent
      self$session$Input$dispatchMouseEvent(
        type = "mouseMoved",
        x = center_x,
        y = center_y,
      )

      for (i in seq_len(n_clicks)) {
        self$session$Input$dispatchMouseEvent(
          type = "mousePressed",
          x = center_x,
          y = center_y,
          button = "left",
          clickCount = i,
        )
        self$session$Input$dispatchMouseEvent(
          type = "mouseReleased",
          x = center_x,
          y = center_y,
          clickCount = i,
          button = "left"
        )
      }
      invisible(self)
    },

    #' @description Click on an element that triggers a download, and wait
    #'   for the download to complete.
    #' @param css CSS selector.
    #' @param dir Directory to save the file in. Will be created if needed.
    #' @param timeout Maximum number of seconds to wait for the element to
    #'   appear and then for the download to complete.
    #' @return The path to the downloaded file, invisibly. The file name is
    #'   determined by the server.
    download = function(css, dir = tempdir(), timeout = 30) {
      private$check_active()
      check_string(dir)
      check_number_decimal(timeout, min = 0)

      dir.create(dir, showWarnings = FALSE, recursive = TRUE)
      self$session$Browser$setDownloadBehavior(
        behavior = "allow",
        downloadPath = normalizePath(dir),
        eventsEnabled = TRUE
      )

      guid <- NULL
      result <- NULL
      unbegin <- self$session$Browser$downloadWillBegin(
        callback_ = function(event) {
          guid <<- guid %||% event$guid
        }
      )
      unprogress <- self$session$Browser$downloadProgress(
        callback_ = function(event) {
          if (identical(event$guid, guid) && event$state != "inProgress") {
            result <<- event
          }
        }
      )
      on.exit({
        unbegin()
        unprogress()
      })

      self$click(css, timeout = timeout)

      done <- now() + timeout
      while (is.null(result) && now() < done) {
        later::run_now(0.1)
      }

      if (is.null(result)) {
        cli::cli_abort("Download did not complete in {timeout} seconds.")
      }
      if (result$state != "completed") {
        cli::cli_abort("Download was {result$state}.")
      }
      invisible(result$filePath)
    },

    #' @description Save a screenshot of the page or of a single element.
    #' @param path Path to save the image to. The format is determined by the
    #'   extension, which must be `.png`, `.jpeg`/`.jpg`, or `.webp`.
    #' @param css CSS selector. If supplied, only the first matching element
    #'   is captured.
    #' @param full_page If `TRUE`, captures the full scrollable page, not just
    #'   the part that is currently visible. Can't be used with `css`.
    #' @return `path`, invisibly.
    screenshot = function(path, css = NULL, full_page = FALSE) {
      private$check_active()
      check_string(path)
      check_string(css, allow_null = TRUE)
      check_bool(full_page)
      if (!is.null(css) && full_page) {
        cli::cli_abort(
          "Can't supply both {.arg css} and {.code full_page = TRUE}."
        )
      }

      ext <- tolower(tools::file_ext(path))
      format <- switch(ext, png = "png", jpg = , jpeg = "jpeg", webp = "webp")
      if (is.null(format)) {
        cli::cli_abort(
          "{.arg path} must end in {.val .png}, {.val .jpeg}, {.val .jpg}, or {.val .webp}."
        )
      }

      clip <- NULL
      if (!is.null(css)) {
        node <- private$wait_for_selector(css)
        self$session$DOM$scrollIntoViewIfNeeded(node)
        box <- private$call_node_js(
          node,
          "function() {
            const r = this.getBoundingClientRect();
            return [r.x + window.scrollX, r.y + window.scrollY, r.width, r.height];
          }"
        )
        if (box[[3]] == 0 || box[[4]] == 0) {
          cli::cli_abort("Element {.str {css}} has zero size.")
        }
        clip <- list(
          x = box[[1]],
          y = box[[2]],
          width = box[[3]],
          height = box[[4]]
        )
      } else if (full_page) {
        size <- self$session$Page$getLayoutMetrics()$cssContentSize
        clip <- list(x = 0, y = 0, width = size$width, height = size$height)
      }
      if (!is.null(clip)) {
        clip$scale <- 1
      }

      # https://chromedevtools.github.io/devtools-protocol/tot/Page/#method-captureScreenshot
      res <- self$session$Page$captureScreenshot(
        format = format,
        clip = clip,
        captureBeyondViewport = !is.null(clip)
      )
      writeBin(jsonlite::base64_dec(res$data), path)
      invisible(path)
    },

    #' @description Save the page as a PDF, as if printed from the browser.
    #' @param path Path to save the PDF to.
    #' @param paper Paper size: either `"letter"`, `"a4"`, or a numeric
    #'   vector giving the width and height in inches.
    #' @param landscape If `TRUE`, uses landscape orientation.
    #' @param background If `TRUE`, prints background colors and images.
    #'   Chrome doesn't print backgrounds by default, but most modern sites
    #'   look mostly blank without them.
    #' @return `path`, invisibly.
    save_pdf = function(
      path,
      paper = c("letter", "a4"),
      landscape = FALSE,
      background = TRUE
    ) {
      private$check_active()
      check_string(path)
      check_bool(landscape)
      check_bool(background)
      if (is.numeric(paper)) {
        if (length(paper) != 2 || anyNA(paper) || any(paper <= 0)) {
          cli::cli_abort(
            "{.arg paper} must be two positive numbers giving width and height."
          )
        }
        size <- paper
      } else {
        paper <- arg_match(paper)
        size <- switch(paper, letter = c(8.5, 11), a4 = c(8.27, 11.69))
      }

      # https://chromedevtools.github.io/devtools-protocol/tot/Page/#method-printToPDF
      res <- self$session$Page$printToPDF(
        paperWidth = size[[1]],
        paperHeight = size[[2]],
        landscape = landscape,
        printBackground = background
      )
      writeBin(jsonlite::base64_dec(res$data), path)
      invisible(path)
    },

    #' @description Save the current state of the page as an HTML file.
    #'
    #' This is a static render of the page: it captures the DOM as it is
    #' right now (including the current values of form inputs), but removes
    #' all `<script>` elements so that the page doesn't re-render or change
    #' when you open it. Other resources (like images and stylesheets) are
    #' not saved, so the file needs internet access to display correctly.
    #' @param path Path to save the HTML to.
    #' @param base If `TRUE`, adds a `<base>` element pointing to the current
    #'   URL so that relative links, images, and stylesheets continue to work
    #'   from the saved file. Ignored if the page already has a `<base>`.
    #' @return `path`, invisibly.
    save_html = function(path, base = TRUE) {
      private$check_active()
      check_string(path)
      check_bool(base)

      js <- paste0(
        "(() => {
          const orig = document.documentElement;
          const doc = orig.cloneNode(true);

          // Sync live form state into attributes so it is serialized
          const fields = 'input, textarea, option';
          const from = orig.querySelectorAll(fields);
          const to = doc.querySelectorAll(fields);
          for (let i = 0; i < from.length; i++) {
            const f = from[i], t = to[i];
            if (f.localName === 'option') {
              t.toggleAttribute('selected', f.selected);
            } else if (f.localName === 'textarea') {
              t.textContent = f.value;
            } else if (f.type === 'checkbox' || f.type === 'radio') {
              t.toggleAttribute('checked', f.checked);
            } else if (f.type !== 'file' && f.type !== 'password') {
              t.setAttribute('value', f.value);
            }
          }

          doc.querySelectorAll('script').forEach(el => el.remove());

          let head = doc.querySelector('head');
          if (!head) {
            head = document.createElement('head');
            doc.prepend(head);
          }
          if (",
        tolower(base),
        " && !doc.querySelector('base')) {
            const el = document.createElement('base');
            el.setAttribute('href', document.baseURI);
            head.prepend(el);
          }
          if (!doc.querySelector('meta[charset]')) {
            const el = document.createElement('meta');
            el.setAttribute('charset', 'utf-8');
            head.prepend(el);
          }

          const doctype = document.doctype ?
            new XMLSerializer().serializeToString(document.doctype) + '\\n' :
            '';
          return doctype + doc.outerHTML;
        })()"
      )
      html <- eval_js(self$session, js)

      con <- file(path, open = "wb")
      on.exit(close(con))
      writeLines(enc2utf8(html), con, useBytes = TRUE)
      invisible(path)
    },

    #' @description Get the current scroll position.
    get_scroll_position = function() {
      private$check_active()
      eval_js(self$session, '({ x: window.scrollX, y: window.scrollY })')
    },

    #' @description Scroll selected element into view.
    #' @param css CSS selector.
    #' @param timeout Maximum number of seconds to wait for the element to
    #'   appear.
    scroll_into_view = function(css, timeout = 5) {
      private$check_active()
      node <- private$wait_for_selector(css, timeout)
      self$session$DOM$scrollIntoViewIfNeeded(node)

      invisible(self)
    },

    #' @description Scroll to specified location
    #' @param top,left Number of pixels from top/left respectively.
    scroll_to = function(top = 0, left = 0) {
      private$check_active()
      check_number_whole(top)
      check_number_whole(left)

      # https://developer.mozilla.org/en-US/docs/Web/API/Window/scrollTo
      eval_js(self$session, paste0("window.scrollTo(", left, ", ", top, ")"))
      invisible(self)
    },

    #' @description Scroll by the specified amount
    #' @param top,left Number of pixels to scroll up/down and left/right
    #'   respectively.
    scroll_by = function(top = 0, left = 0) {
      private$check_active()
      check_number_whole(top)
      check_number_whole(left)

      # https://developer.mozilla.org/en-US/docs/Web/API/Window/scrollBy
      eval_js(self$session, paste0("window.scrollBy(", left, ", ", top, ")"))
      invisible(self)
    },

    #' @description Type text in the selected element
    #' @param css CSS selector.
    #' @param text A single string containing the text to type.
    #' @param clear If `TRUE`, delete any existing text in the element before
    #'   typing. If `FALSE`, the default, the text is added at the cursor.
    #' @param timeout Maximum number of seconds to wait for the element to
    #'   appear.
    type = function(css, text, clear = FALSE, timeout = 5) {
      private$check_active()
      check_string(text)
      check_bool(clear)

      node <- private$wait_for_selector(css, timeout)
      self$session$DOM$focus(node)
      if (clear) {
        # Select existing text, then delete it with a real key press so
        # that the page sees the usual input events
        private$call_node_js(
          node,
          "function() {
            if (this.select) this.select(); else document.execCommand('selectAll');
          }"
        )
        desc <- as_key_desc("Backspace")
        exec(self$session$Input$dispatchKeyEvent, type = "keyDown", !!!desc)
        exec(self$session$Input$dispatchKeyEvent, type = "keyUp", !!!desc)
      }
      if (text != "") {
        self$session$Input$insertText(text)
      }

      invisible(self)
    },

    #' @description Select an option in a `<select>` element.
    #' @param css CSS selector.
    #' @param value,text A single string giving the value or the visible text
    #'   of the option to select. Supply exactly one.
    #' @param timeout Maximum number of seconds to wait for the element to
    #'   appear.
    select = function(css, value, text, timeout = 5) {
      private$check_active()
      check_exclusive(value, text)

      node <- private$wait_for_selector(css, timeout)
      if (!missing(value)) {
        check_string(value)
        by <- "value"
        target <- value
      } else {
        check_string(text)
        by <- "text"
        target <- text
      }

      tag <- tolower(private$call_node_method(node[[1]], ".tagName"))
      if (tag != "select") {
        cli::cli_abort(
          "{.str {css}} selects a `<{tag}>` element, not a `<select>`."
        )
      }

      js <- paste0(
        "function() {",
        " for (const opt of this.options) {",
        "   const label = opt.text.trim();",
        if (by == "value") {
          paste0("   if (opt.value === ", js_string(target), ") {")
        } else {
          paste0("   if (label === ", js_string(target), ") {")
        },
        "     this.value = opt.value;",
        "     this.dispatchEvent(new Event('input', {bubbles: true}));",
        "     this.dispatchEvent(new Event('change', {bubbles: true}));",
        "     return true;",
        "   }",
        " }",
        " return false;",
        "}"
      )
      out <- private$call_node_js(node[[1]], js)
      if (!isTRUE(out)) {
        cli::cli_abort(
          "No option with {by} {.str {target}} in {.str {css}}."
        )
      }

      invisible(self)
    },

    #' @description Simulate pressing a single key (including special keys).
    #' @param css CSS selector.
    #' @param key_code Name of key. You can see a complete list of known
    #'   keys at <https://pptr.dev/api/puppeteer.keyinput>.
    #' @param modifiers A character vector of modifiers. Must be one or more
    #'   of `"Shift`, `"Control"`, `"Alt"`, or `"Meta"`.
    #' @param timeout Maximum number of seconds to wait for the element to
    #'   appear.
    press = function(css, key_code, modifiers = character(), timeout = 5) {
      private$check_active()
      desc <- as_key_desc(key_code, modifiers)

      node <- private$wait_for_selector(css, timeout)
      self$session$DOM$focus(node)

      exec(self$session$Input$dispatchKeyEvent, type = "keyDown", !!!desc)
      exec(self$session$Input$dispatchKeyEvent, type = "keyUp", !!!desc)

      invisible(self)
    }
  ),

  private = list(
    document = NULL,
    url = NULL,
    settings = NULL,

    # Create a new session and navigate it to `url`
    open = function(url, error = caller_env()) {
      self$session <- stealth_session(
        mode = private$settings$mode,
        view = private$settings$view,
        browser = private$settings$browser,
        error = error
      )
      private$document <- DocumentRoot$new(self$session)

      # Track the current url so we can reopen it if the session dies
      private$url <- url
      self$session$Page$frameNavigated(callback_ = function(event) {
        if (is.null(event$frame$parentId)) {
          private$url <- event$frame$url
        }
      })

      # Subscribe to load event before navigating to avoid a race
      # https://github.com/rstudio/chromote/issues/102
      load_event <- self$session$Page$loadEventFired(
        wait_ = FALSE,
        timeout_ = private$settings$timeout
      )
      page_loaded <- self$session$Page$navigate(url, wait_ = FALSE) |>
        promises::then(function(res) {
          if (!is.null(res$errorText)) {
            cli::cli_abort(res$errorText, call = NULL)
          }
          load_event
        }) |>
        promises::catch(function(cnd) {
          cli::cli_abort(
            "Failed to load {.url {url}}",
            call = error,
            parent = cnd
          )
        })

      withCallingHandlers(
        self$session$wait_for(page_loaded),
        error = function(cnd) try(self$session$close(), silent = TRUE)
      )
    },

    closed = FALSE,

    finalize = function() {
      self$close()
    },

    check_active = function(call = caller_env()) {
      if (private$closed) {
        cli::cli_abort("Can't use a closed {.cls LiveHTML}.", call = call)
      }
      if (!self$session$is_active()) {
        private$open(private$url)
      }
    },

    wait_for_selector = function(css, timeout = 5, call = caller_env()) {
      check_number_decimal(timeout, min = 0, call = call)
      js <- glue::glue(
        "
        new Promise(resolve => {{
          const sel = {js_string(css)};
          if (document.querySelector(sel)) return resolve(true);
          const obs = new MutationObserver(() => {{
            if (document.querySelector(sel)) {{
              obs.disconnect(); clearTimeout(timer); resolve(true);
            }}
          }});
          obs.observe(document, {{childList: true, subtree: true, attributes: true}});
          const timer = setTimeout(() => {{ obs.disconnect(); resolve(false); }}, {timeout * 1000});
        }})
        "
      )
      res <- self$session$Runtime$evaluate(
        js,
        awaitPromise = TRUE,
        returnByValue = TRUE,
        timeout_ = timeout + 1
      )
      if (!is.null(res$exceptionDetails)) {
        cli::cli_abort("Invalid selector {.str {css}}.", call = call)
      }
      if (!isTRUE(res$result$value)) {
        cli::cli_abort(
          "Failed to find selector {.str {css}} in {timeout} seconds.",
          call = call
        )
      }
      private$find_node(css)
    },

    # Parse the current state of the page into a static xml2 document
    snapshot = function() {
      html <- eval_js(self$session, "document.documentElement.outerHTML")
      xml2::read_html(html)
    },

    # Return the node id of the first element matching `css`
    find_node = function(css) {
      query <- function() {
        self$session$DOM$querySelector(private$document$id(), css)$nodeId
      }
      # Cached root may be stale if the page navigated before the
      # documentUpdated event was processed; refresh and retry once
      tryCatch(query(), error = function(cnd) {
        private$document$reset()
        query()
      })
    },

    # Inspired by https://github.com/rstudio/shinytest2/blob/v1/R/chromote-methods.R
    # Evaluate `js_fun` with `this` bound to `node_id`, returning an R value
    call_node_js = function(node_id, js_fun) {
      # https://chromedevtools.github.io/devtools-protocol/tot/Runtime/#method-callFunctionOn
      self$session$Runtime$callFunctionOn(
        js_fun,
        objectId = private$object_id(node_id),
        returnByValue = TRUE
      )$result$value
    },

    # Evaluate `.method` on `node_id`, returning an R value
    call_node_method = function(node_id, method) {
      js_fun <- paste0("function() { return this", method, "}")
      private$call_node_js(node_id, js_fun)
    },

    object_id = function(node_id) {
      # https://chromedevtools.github.io/devtools-protocol/tot/DOM/#method-resolveNode
      self$session$DOM$resolveNode(node_id)$object$objectId
    }
  )
)

now <- function() proc.time()[[3]]

# Caches the document's root node id, dropping it whenever the page
# navigates or replaces its document (which invalidates all node ids)
DocumentRoot <- R6::R6Class(
  "DocumentRoot",
  public = list(
    initialize = function(session) {
      private$session <- session
      session$DOM$documentUpdated(callback_ = function(...) self$reset())
    },

    id = function() {
      private$root <- private$root %||%
        private$session$DOM$getDocument(depth = 0)$root$nodeId
      private$root
    },

    reset = function() {
      private$root <- NULL
      invisible(self)
    }
  ),
  private = list(
    session = NULL,
    root = NULL
  )
)

# Evaluate `expr` in the page, returning the result as an R value
eval_js <- function(session, expr) {
  session$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
}

# Escape a string for inclusion in JavaScript source code
js_string <- function(x) {
  x <- gsub("\\", "\\\\", x, fixed = TRUE)
  x <- gsub('"', '\\"', x, fixed = TRUE)
  x <- gsub("\n", "\\n", x, fixed = TRUE)
  paste0('"', x, '"')
}

#' @export
html_table.LiveHTML <- function(
  x,
  header = NA,
  trim = TRUE,
  fill = deprecated(),
  dec = ".",
  na.strings = "NA",
  convert = TRUE
) {
  tables <- html_elements(x, "table")
  html_table(
    tables,
    header = header,
    trim = trim,
    fill = fill,
    dec = dec,
    na.strings = na.strings,
    convert = convert
  )
}
#' @export
html_elements.LiveHTML <- function(x, css, xpath) {
  x$html_elements(css, xpath)
}

#' @export
html_element.LiveHTML <- function(x, css, xpath) {
  out <- html_elements(x, css, xpath)
  if (length(out) == 0) {
    xml2::xml_missing()
  } else {
    out[[1]]
  }
}

# helpers -----------------------------------------------------------------

# Creates a chromote session that hides signs of automation (#407), using
# our own browser (rather than chromote's shared default) so that we can
# launch it with extra flags. By default the browser is shared by all
# sessions (see `default_live_browser()`).
stealth_session <- function(
  mode = c("headless", "visible"),
  view = c("desktop", "mobile"),
  browser = NULL,
  error = caller_env()
) {
  mode <- arg_match(mode, error_call = error)
  view <- arg_match(view, error_call = error)

  browser <- browser %||% default_live_browser(mode)
  session <- chromote::ChromoteSession$new(
    parent = browser,
    mobile = view == "mobile",
    width = if (view == "mobile") 390 else 1280,
    height = if (view == "mobile") 844 else 800
  )

  # Even with headless=new, the UA contains "HeadlessChrome"; fix that
  # while keeping the correct platform and version
  ua <- eval_js(session, "navigator.userAgent")
  session$Network$setUserAgentOverride(
    gsub("HeadlessChrome", "Chrome", ua, fixed = TRUE)
  )

  session
}

# Package-wide browsers (one per mode) shared by all read_html_live()
# calls, so we don't pay the cost of launching Chrome for every session.
# Closed when the package is unloaded.
default_live_browser <- function(mode) {
  key <- paste0("live_browser_", mode)
  browser <- the[[key]]
  if (is.null(browser) || !browser$is_active()) {
    headless <- if (mode == "headless") "new" else "false"
    local_options(chromote.headless = headless)
    browser <- new_stealth_browser()
    the[[key]] <- browser
  }
  browser
}

close_live_browsers <- function() {
  for (mode in c("headless", "visible")) {
    browser <- the[[paste0("live_browser_", mode)]]
    if (!is.null(browser)) {
      try(browser$close(), silent = TRUE)
    }
  }
}

# Launch a browser with automation tells disabled (#407). If you create one
# yourself, you are responsible for closing it.
new_stealth_browser <- function() {
  check_installed("chromote", version = "0.5.0")
  chromote::Chromote$new(
    browser = chromote::Chrome$new(
      args = c(
        chromote::default_chrome_args(),
        "--disable-blink-features=AutomationControlled"
      )
    )
  )
}

has_chromote <- function() {
  tryCatch(
    {
      default <- chromote::default_chromote_object()
      local_bindings(default_timeout = 5, .env = default)
      startup <- default$new_session(wait_ = FALSE)
      default$wait_for(startup)
      TRUE
    },
    error = function(cnd) {
      FALSE
    }
  )
}


as_key_desc <- function(
  key,
  modifiers = character(),
  error_call = caller_env()
) {
  check_string(key, call = error_call)
  modifiers <- arg_match(
    modifiers,
    values = c("Alt", "Control", "Meta", "Shift"),
    multiple = TRUE,
    error_call = error_call
  )

  if (!has_name(keydefs, key)) {
    cli::cli_abort("No key definition for {.str {key}}.")
  }

  def <- keydefs[[key]]
  desc <- list()

  desc$key <- def$key %||% ""
  if ("Shift" %in% modifiers && has_name(def, "shiftKey")) {
    desc$key <- def$shiftKey
  }

  desc$windowsVirtualKeyCode <- def$keyCode %||% 0
  if ("Shift" %in% modifiers && has_name(def, "shiftKeyCode")) {
    desc$windowsVirtualKeyCode <- def$shiftKeyCode
  }

  desc$code <- def$code %||% ""
  desc$location <- def$location %||% 0

  desc$text <- if (nchar(desc$key) == 1) def$key else def$text
  # no elements have shiftText field

  #  if any modifiers besides shift are pressed, no text should be sent
  if (any(modifiers != "Shift")) {
    desc$text <- ''
  }

  desc$modifiers <- sum(c(Alt = 1, Control = 2, Meta = 4, Shift = 8)[modifiers])
  desc
}
