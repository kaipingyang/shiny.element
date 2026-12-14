# Fixture for test-browser-form-composed.R: el_form_item() holding the
# package's own components, as upstream's <el-form-item prop> holds an
# <el-input v-model>: the form's model follows them, its rules check them,
# its disabled reaches them, and each keeps its own input and update.
library(shiny)

ui <- el_page(
  dev = TRUE,
  el_form(
    id = "frm",
    reset_label = "Reset",
    el_form_item(
      "Name",
      el_input("nm", value = "Ada"),
      prop = "name",
      rules = el_rule(required = TRUE, message = "Name is required")
    ),
    el_form_item(
      "City",
      el_select("city", choices = c(Beijing = "bj", Shanghai = "sh")),
      prop = "city",
      rules = el_rule(
        required = TRUE,
        message = "Pick a city",
        trigger = "change"
      )
    ),
    el_form_field("age", "input-number", label = "Age", value = 30),
    el_form_item("Note", tags$span(id = "note", "plain markup"))
  ),
  actionButton("set_name", "update_el_input"),
  actionButton("set_model", "update_el_form model"),
  actionButton("set_fields", "update_el_form fields"),
  actionButton("dis", "disable form"),
  verbatimTextOutput("out")
)

server <- function(input, output, session) {
  observeEvent(input$set_name, update_el_input(session, "nm", value = "Grace"))
  observeEvent(
    input$set_model,
    update_el_form(session, "frm", model = list(city = "sh"))
  )
  observeEvent(
    input$set_fields,
    update_el_form(
      session,
      "frm",
      fields = list(
        el_form_field("age", "input-number", label = "Age"),
        el_form_field("email", "input", label = "Email", value = "a@b.c")
      )
    )
  )
  observeEvent(input$dis, update_el_form(session, "frm", disabled = TRUE))
  output$out <- renderText(jsonlite::toJSON(
    list(
      form = input$frm,
      valid = input$frm_valid,
      submit = input$frm_submit,
      nm = input$nm,
      city = input$city
    ),
    auto_unbox = TRUE,
    null = "null"
  ))
}

shinyApp(ui, server)
