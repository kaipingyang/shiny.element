# Fixture for test-browser-form-disabled.R: Element's form passes its
# disabled to the controls inside it that leave theirs unset, as
# upstream's useFormDisabled() does; one given disabled = FALSE keeps it.
library(shiny)

ui <- el_page(
  dev = TRUE,
  vue_app(
    "frm",
    template = el$form(
      `:disabled` = "dis",
      el$form_item(label = "button", el_button("f_button", "Go")),
      el$form_item(
        label = "cascader",
        el_cascader(
          "f_cascader",
          options = list(list(value = "a", label = "A"))
        )
      ),
      el$form_item(
        label = "checkbox",
        el_checkbox_group("f_checkbox_group", choices = c("a", "b"))
      ),
      el$form_item(label = "date", el_date_picker("f_date_picker")),
      el$form_item(label = "color", el_color_picker("f_color_picker")),
      el$form_item(
        label = "number",
        el_input_number("f_input_number", value = 5)
      ),
      el$form_item(label = "input", el_input("f_input")),
      el$form_item(label = "rate", el_rate("f_rate")),
      el$form_item(
        label = "select",
        el_select("f_select", choices = c("a", "b"))
      ),
      el$form_item(label = "slider", el_slider("f_slider", value = 30)),
      el$form_item(label = "switch", el_switch("f_switch")),
      el$form_item(label = "upload", el_upload("f_upload")),
      el$form_item(
        label = "radio",
        el_radio_group("f_radio_group", choices = c("a", "b"))
      ),
      el$form_item(label = "explicit", el_input("f_explicit", disabled = FALSE))
    ),
    data = list(dis = FALSE),
    use = "shinyElement.plugin"
  ),
  actionButton("upd_on", "update disabled = TRUE"),
  actionButton("upd_na", "update disabled = NA")
)

server <- function(input, output, session) {
  observeEvent(
    input$upd_on,
    update_el_input(session, "f_input", disabled = TRUE)
  )
  observeEvent(input$upd_na, update_el_input(session, "f_input", disabled = NA))
}

shinyApp(ui, server)
