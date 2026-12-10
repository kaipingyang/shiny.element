# Fixture for test-browser-table-v2-edit.R: el_table_v2()'s selection
# column, editable columns and rows updated by key, flat and as a tree.
library(shiny)

flat <- data.frame(
  key = c("k1", "k2", "k3"),
  title = c("a", "b", "c"),
  n = c(1, 2, 3),
  kind = c("x", "y", "x")
)
tree <- list(
  list(
    id = "p1",
    name = "P1",
    children = list(
      list(id = "c11", name = "C11"),
      list(id = "c12", name = "C12")
    )
  ),
  list(
    id = "p2",
    name = "P2",
    children = list(
      list(id = "c21", name = "C21"),
      list(id = "c22", name = "C22")
    )
  )
)

ui <- el_page(
  dev = TRUE,
  el_table_v2(
    "t",
    data = flat,
    row_key = "key",
    selection = TRUE,
    columns = list(
      el_table_v2_column("title", "Title", editable = TRUE),
      el_table_v2_column("n", "N", editable = "number", editor = list(min = 0)),
      el_table_v2_column(
        "kind",
        "Kind",
        editable = "select",
        editor = list(choices = c("x", "y"))
      )
    ),
    table_v2_width = 600,
    height = 250
  ),
  el_table_v2(
    "tr",
    data = tree,
    selection = TRUE,
    expand_column_key = "name",
    default_expanded_row_keys = c("p1", "p2"),
    columns = list(el_table_v2_column("name", "Name", width = 200)),
    table_v2_width = 400,
    height = 300
  ),
  actionButton("row", "row"),
  actionButton("subset", "subset"),
  actionButton("pick", "pick"),
  actionButton("ins", "ins"),
  actionButton("del", "del"),
  actionButton("child", "child"),
  verbatimTextOutput("vals")
)

server <- function(input, output, session) {
  output$vals <- renderText(paste0(
    "edit=",
    jsonlite::toJSON(input$t_cell_edit, auto_unbox = TRUE),
    "\nsel=",
    paste(input$t_selection_change, collapse = ","),
    "\ntree=",
    paste(sort(unlist(input$tr_selection_change)), collapse = ",")
  ))
  # a refused edit is put back
  observeEvent(input$t_cell_edit, {
    e <- input$t_cell_edit
    if (identical(e$value, "bad")) {
      update_el_table_v2(
        id = "t",
        replace = stats::setNames(list(e$old), e$column),
        at = e$row
      )
    }
  })
  observeEvent(input$row, {
    update_el_table_v2(id = "t", replace = list(title = "srv"), at = "k3")
  })
  observeEvent(input$subset, {
    update_el_table_v2(id = "t", data = flat[2:3, ])
  })
  observeEvent(input$pick, update_el_table_v2(id = "t", selected = "k3"))
  observeEvent(input$ins, {
    update_el_table_v2(
      id = "t",
      insert = list(key = "k0", title = "z", n = 0, kind = "y"),
      at = "k2"
    )
  })
  observeEvent(input$del, update_el_table_v2(id = "t", delete = "k3"))
  observeEvent(input$child, {
    update_el_table_v2(id = "tr", replace = list(name = "C22!"), at = "c22")
  })
}

shinyApp(ui, server)
