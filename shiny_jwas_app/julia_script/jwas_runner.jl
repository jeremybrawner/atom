# Step 0: Install and load packages
using Pkg
Pkg.add("JWAS")
Pkg.add("DataFrames")
Pkg.add("CSV")
Pkg.add("Statistics")
Pkg.add("ArgParse")

using JWAS, DataFrames, CSV, Statistics, ArgParse, JWAS.Datasets

function main()
    s = ArgParseSettings()

    @add_arg_table s begin
        "--phenofile"
            help = "Path to the phenotype file"
            required = true
        "--pedfile"
            help = "Path to the pedigree file"
            required = true
        "--genofile"
            help = "Path to the genotype file"
            required = true
        "--model_equation"
            help = "Model equation string"
            required = true
        "--covariates"
            help = "Comma-separated list of covariates"
            default = ""
        "--random_effects"
            help = "Comma-separated list of random effects"
            default = ""
        "--random_effects_with_pedigree"
            help = "Comma-separated list of random effects with pedigree"
            default = ""
        "--output_dir"
            help = "Directory to save output files"
            required = true
    end

    parsed_args = parse_args(ARGS, s)

    # Step 2: Read data
    phenotypes = CSV.read(parsed_args["phenofile"],DataFrame,delim = ',',header=true,missingstring=["NA"])
    pedigree   = get_pedigree(parsed_args["pedfile"],separator=",",header=true);
    genotypes  = get_genotypes(parsed_args["genofile"],separator=',',method="BayesC");

    # Step 3: Build Model Equations
    model = build_model(parsed_args["model_equation"]);

    # Step 4: Set Factors or Covariates
    if parsed_args["covariates"] != ""
        covariates = split(parsed_args["covariates"], ',')
        for cov in covariates
            set_covariate(model, cov)
        end
    end

    # Step 5: Set Random or Fixed Effects
    if parsed_args["random_effects"] != ""
        random_effects = split(parsed_args["random_effects"], ',')
        for effect in random_effects
            set_random(model, effect)
        end
    end

    if parsed_args["random_effects_with_pedigree"] != ""
        random_effects_pedigree = split(parsed_args["random_effects_with_pedigree"], ',')
        for effect in random_effects_pedigree
            set_random(model, effect, pedigree)
        end
    end

    # Step 6: Run Analysis
    out = runMCMC(model,phenotypes,output_folder=parsed_args["output_dir"]);

    # Step 7: Check Accuracy and save results
    if "EBV_y1" in keys(out) && "bv1" in names(phenotypes)
        results    = innerjoin(out["EBV_y1"], phenotypes, on = :ID)
        accuracy  = cor(results[!,:EBV],results[!,:bv1])
        # Save accuracy
        CSV.write(joinpath(parsed_args["output_dir"], "accuracy.csv"), DataFrame(accuracy=accuracy))
    end

    # The runMCMC function already saves the output to files.
    # We can just let the R script read them from the output_dir.
    # The files are:
    # - posterior_samples_var.csv (variance components)
    # - posterior_samples_bet.csv (fixed effects)
    # - EBV.csv (random effect predictions)
    # Let's rename them to be more explicit
    output_dir = parsed_args["output_dir"]
    mv(joinpath(output_dir, "posterior_samples_var.csv"), joinpath(output_dir, "variance_components.csv"), force=true)
    mv(joinpath(output_dir, "posterior_samples_bet.csv"), joinpath(output_dir, "fixed_effects.csv"), force=true)

    # EBV is more complex as it can have multiple files
    # We will just read the files starting with EBV in R.
end

main()
