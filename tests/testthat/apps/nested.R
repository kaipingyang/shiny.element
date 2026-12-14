# Components rendered inside others as children of their own: a form's
# item around an input, a tooltip around a button, a child shown later by
# v-if, a vue_app() with no component library around an Element one.
library(shiny)

ui <- el_page(
  dev = TRUE,
  vue_app(
    "frm",
    template = el$form(
      ref = "form",
      `:model` = "m",
      `:rules` = "rules",
      el$form_item(label = "Name", prop = "name", el_input("name")),
      htmltools::tags$div(`v-if` = "more", el_switch("later", value = TRUE)),
      htmltools::tags$button(id = "more", `@click` = "more = !more", "more")
    ),
    data = list(
      m = list(name = ""),
      more = FALSE,
      rules = list(name = list(list(required = TRUE, message = "req")))
    ),
    use = "shinyElement.plugin"
  ),
  el_tooltip("tip", el_button("btn", "Go"), content = "hi there"),
  vue_app("plain", template = htmltools::tags$div(el_tag("tg", "Tag"))),
  # an entry's content holding a component, drawn in the timeline's template
  el_timeline(
    "tl",
    items = list(
      el_timeline_item(el_button("tl_btn", "In a timeline"), timestamp = "now"),
      el_timeline_item("plain text", timestamp = "then")
    )
  ),
  verbatimTextOutput("seen"),
  actionButton("upd", "update")
)

server <- function(input, output, session) {
  output$seen <- renderText(paste0(
    "name=",
    input$name,
    " btn=",
    input$btn,
    " tl_btn=",
    input$tl_btn,
    " later=",
    if (is.null(input$later)) "NULL" else input$later
  ))
  observeEvent(input$upd, {
    update_el_input(session, "name", value = "Ann")
    update_el_button(session, "btn", label = "Went")
  })
}

shinyApp(ui, server)
