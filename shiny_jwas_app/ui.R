library(shiny)

shinyUI(fluidPage(

    titlePanel("JWAS Analysis Runner"),

    sidebarLayout(
        sidebarPanel(
            fileInput("phenofile", "Choose Phenotype File (CSV)",
                      accept = c("text/csv", "text/comma-separated-values,text/plain", ".csv")),
            fileInput("pedfile", "Choose Pedigree File (CSV)",
                      accept = c("text/csv", "text/comma-separated-values,text/plain", ".csv")),
            fileInput("genofile", "Choose Genotype File (CSV)",
                      accept = c("text/csv", "text/comma-separated-values,text/plain", ".csv")),

            hr(),

            textInput("model_equation", "Model Equation", value = "y1 = intercept + x1 + ID + genotypes"),
            textInput("covariates", "Covariates (comma-separated)", value = "x1"),
            textInput("random_effects", "Random Effects (comma-separated)", value = ""),
            textInput("random_effects_with_pedigree", "Random Effects with Pedigree (comma-separated)", value = "ID"),

            hr(),

            actionButton("run", "Run Analysis")
        ),

        mainPanel(
            tabsetPanel(type = "tabs",
                        tabPanel("Variance Components", dataTableOutput("variance_components")),
                        tabPanel("Fixed Effects", dataTableOutput("fixed_effects")),
                        tabPanel("Random Effects (EBV)", dataTableOutput("ebv")),
                        tabPanel("Accuracy", textOutput("accuracy")),
                        tabPanel("Logs", verbatimTextOutput("logs"))
            )
        )
    )
))
