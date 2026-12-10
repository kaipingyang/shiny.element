# Feedback Handler Dependency

Loads the JavaScript handlers for
[`el_notification()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_notification.md),
[`el_message()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_message.md),
[`el_message_box()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_message_box.md)
and
[`el_loading()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_loading.md).
Included by
[`use_element()`](https://kaipingyang.github.io/shiny.element/dev/reference/use_element.md),
[`el_page()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_page.md)
and every component; a page with none of them, as a plain
[`fluidPage()`](https://rdrr.io/pkg/shiny/man/fluidPage.html) calling
only
[`el_message()`](https://kaipingyang.github.io/shiny.element/dev/reference/el_message.md),
needs it in its UI.

## Usage

``` r
el_feedback_dependency()
```

## Value

An htmlDependency object.

## Examples

``` r
el_feedback_dependency()
#> List of 10
#>  $ name      : chr "el-feedback-handler"
#>  $ version   : chr "1.0.0"
#>  $ src       :List of 1
#>   ..$ file: chr "/home/runner/work/_temp/Library/shiny.element/js"
#>  $ meta      : NULL
#>  $ script    : chr "el-feedback-handler.js"
#>  $ stylesheet: NULL
#>  $ head      : NULL
#>  $ attachment: NULL
#>  $ package   : NULL
#>  $ all_files : logi TRUE
#>  - attr(*, "class")= chr "html_dependency"
```
