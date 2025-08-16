library(shiny)

function(input, output, session) {

    log_data <- reactiveVal("")

    observeEvent(input$run, {
        showNotification("Running JWAS analysis... This may take some time.", type = "message", duration = NULL, id = "run_notification")

        output_dir <- file.path(tempdir(), "jwas_output", format(Sys.time(), "%Y%m%d_%H%M%S"))
        dir.create(output_dir, recursive = TRUE)

        pheno_path <- if (!is.null(input$phenofile)) input$phenofile$datapath else file.path("data", "phenotypes.csv")
        ped_path <- if (!is.null(input$pedfile)) input$pedfile$datapath else file.path("data", "pedigree.csv")
        geno_path <- if (!is.null(input$genofile)) input$genofile$datapath else file.path("data", "genotypes.csv")

        julia_script_path <- file.path("julia_script", "jwas_runner.jl")

        args <- c(
            julia_script_path,
            "--phenofile", pheno_path,
            "--pedfile", ped_path,
            "--genofile", geno_path,
            "--model_equation", input$model_equation,
            "--output_dir", output_dir
        )

        if (nchar(input$covariates) > 0) {
            args <- c(args, "--covariates", input$covariates)
        }
        if (nchar(input$random_effects) > 0) {
            args <- c(args, "--random_effects", input$random_effects)
        }
        if (nchar(input$random_effects_with_pedigree) > 0) {
            args <- c(args, "--random_effects_with_pedigree", input$random_effects_with_pedigree)
        }

        log_output <- ""
        tryCatch({
            log_output <- system2("julia", args, stdout = TRUE, stderr = TRUE)
            log_data(paste(log_output, collapse = "\n"))
            showNotification("Analysis finished successfully!", type = "message", duration = 5, id = "run_notification")
        }, error = function(e) {
            log_data(paste("Error executing Julia script:", e$message, "\n\nOutput:\n", paste(log_output, collapse = "\n")))
            showNotification("Error during analysis. Check logs for details.", type = "error", duration = 10, id = "run_notification")
            return()
        })

        vc_file <- file.path(output_dir, "variance_components.csv")
        if (file.exists(vc_file)) {
            output$variance_components <- renderDataTable({ read.csv(vc_file) })
        } else {
            output$variance_components <- renderDataTable(NULL)
        }

        fe_file <- file.path(output_dir, "fixed_effects.csv")
        if (file.exists(fe_file)) {
            output$fixed_effects <- renderDataTable({ read.csv(fe_file) })
        } else {
            output$fixed_effects <- renderDataTable(NULL)
        }

        ebv_files <- list.files(output_dir, pattern = "^EBV.*\\.csv$", full.names = TRUE)
        if (length(ebv_files) > 0) {
            output$ebv <- renderDataTable({ read.csv(ebv_files[1]) })
        } else {
            output$ebv <- renderDataTable(NULL)
        }

        acc_file <- file.path(output_dir, "accuracy.csv")
        if (file.exists(acc_file)) {
            output$accuracy <- renderText({
                acc_df <- read.csv(acc_file)
                paste("Correlation accuracy:", round(acc_df$accuracy[1], 4))
            })
        } else {
             output$accuracy <- renderText("Accuracy not calculated.")
        }
    })

    output$logs <- renderPrint({
        cat(log_data())
    })
}
