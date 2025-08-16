# JWAS Analysis Runner Shiny App

This Shiny application provides a graphical user interface for running genomic analyses using the `JWAS` package in Julia.

## Prerequisites

Before running the app, please ensure you have the following installed:

1.  **R and RStudio:** The application is built using R and Shiny and is intended to be run from RStudio.
2.  **Julia:** The analysis backend is a Julia script. You must have Julia installed and accessible from the command line. You can check this by opening a terminal (or the RStudio terminal) and running `julia --version`.
3.  **R Packages:** You will need the `shiny` package in R. You can install it from the R console:
    ```R
    install.packages("shiny")
    ```
4.  **Julia Packages:** The Julia script requires several packages (`JWAS`, `DataFrames`, `CSV`, `Statistics`, `ArgParse`). The script is configured to install these automatically the first time it runs, but this requires an internet connection.

## How to Run the App

1.  **Open RStudio.**
2.  **Set the Working Directory:** Set the R session's working directory to the `shiny_jwas_app` folder (the same folder that contains this README file). You can do this using the RStudio menu: `Session > Set Working Directory > Choose Directory...` and selecting the `shiny_jwas_app` folder.
3.  **Run the App:** In the R console, run the following command:
    ```R
    library(shiny)
    runApp()
    ```
    This will launch the Shiny app in a new window or in your default web browser.

## Using the Application

The application interface is divided into a sidebar for inputs and a main panel for outputs.

### Sidebar Panel (Inputs)

1.  **File Inputs:**
    *   **Phenotype, Pedigree, and Genotype Files:** You can upload your own data files in CSV format. If you do not upload any files, the application will automatically use the example data located in the `data/` directory.

2.  **Model Specification:**
    *   **Model Equation:** Define the model to be fitted, following the `JWAS` syntax. The default is `y1 = intercept + x1 + ID + genotypes`.
    *   **Covariates:** A comma-separated list of covariates to include in the model (e.g., `x1,x3`).
    *   **Random Effects:** A comma-separated list of random effects (e.g., `x2`).
    *   **Random Effects with Pedigree:** A comma-separated list of random effects that are associated with the provided pedigree (e.g., `ID,dam`).

3.  **Run Analysis:**
    *   Click the **"Run Analysis"** button to start the computation. A notification will appear, and the analysis will run in the background. Please be patient, as this may take some time depending on the size of your data.

### Main Panel (Outputs)

The results of the analysis are displayed in several tabs:

*   **Variance Components:** A table showing the posterior means and standard deviations of the variance components for the random effects in the model.
*   **Fixed Effects:** A table of the estimates for the fixed effects.
*   **Random Effects (EBV):** A table of the Estimated Breeding Values (EBVs) for the random effects. If the model includes multiple random effects, this tab will display the results for the first one.
*   **Accuracy:** If your phenotype data includes a `bv1` column (true breeding value), the app will calculate and display the correlation between the predicted EBVs and the true breeding values.
*   **Logs:** Shows the output from the Julia script, which is useful for debugging and checking the status of the analysis. The first time you run the app, you will see the Julia package installation process here.
