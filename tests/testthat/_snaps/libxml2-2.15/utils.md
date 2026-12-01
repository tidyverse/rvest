# minimal html doesn't change unexpectedly

    Code
      cat(as.character(minimal_html("<p>Hi")))
    Output
      <!DOCTYPE html>
      <html>
      <head>
      <meta charset="UTF-8">
      <title></title>
      </head>
      <body><p>Hi</p></body>
      </html>

