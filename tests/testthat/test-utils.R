test_that("can truncate strings", {
  expect_equal(str_trunc("abcdef", 10), "abcdef")
  expect_equal(str_trunc("abcdef", 4), "a...")
})

test_that("minimal html doesn't change unexpectedly", {
  # libxml2 2.15 changed how <meta charset> is serialized
  libxml2_new <- xml2:::libxml2_version() >= "2.15.0"
  expect_snapshot(
    cat(as.character(minimal_html("<p>Hi"))),
    variant = if (libxml2_new) "libxml2-2.15" else "libxml2-pre-2.15"
  )
})
