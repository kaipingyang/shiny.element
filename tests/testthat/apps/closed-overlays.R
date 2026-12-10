# A dialog and a drawer never opened: Element renders their content on
# first open (`v-if="rendered"`), so a component inside reports and takes
# updates before it exists; shinyjs hides and shows the overlays' hosts.
library(shiny)

ui <- el_page(
  dev = TRUE,
  shinyjs::useShinyjs(),
  el_dialog(
    "dlg",
    title = "Closed",
    content = el_input("dlg_in", value = "first")
  ),
  el_drawer(
    "drw",
    title = "Closed drawer",
    content = el_input_number("drw_num", value = 3)
  ),
  actionButton("upd", "update"),
  actionButton("open_dlg", "open dialog"),
  actionButton("open_drw", "open drawer"),
  actionButton("hide_dlg", "hide dialog"),
  actionButton("show_dlg", "show dialog"),
  actionButton("hide_drw", "hide drawer"),
  actionButton("show_drw", "show drawer"),
  verbatimTextOutput("vals")
)

server <- function(input, output, session) {
  output$vals <- renderText(paste0(
    "dlg_in=",
    format(input$dlg_in),
    "\ndrw_num=",
    format(input$drw_num)
  ))
  observeEvent(input$upd, {
    update_el_input(id = "dlg_in", value = "updated")
    update_el_input_number(id = "drw_num", value = 7)
  })
  observeEvent(input$open_dlg, update_el_dialog(id = "dlg", visible = TRUE))
  observeEvent(input$open_drw, update_el_drawer(id = "drw", visible = TRUE))
  observeEvent(input$hide_dlg, shinyjs::hide("dlg"))
  observeEvent(input$show_dlg, shinyjs::show("dlg"))
  observeEvent(input$hide_drw, shinyjs::hide("drw"))
  observeEvent(input$show_drw, shinyjs::show("drw"))
}

shinyApp(ui, server)
