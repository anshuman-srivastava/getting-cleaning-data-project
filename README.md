# Getting and Cleaning Data - Course Project

This is the course project for the Getting and Cleaning Data Coursera course.
The R script, `run_analysis.R`, does the following:

1. Download the dataset if it does not already exist in the working directory
2. Load the activity and feature info
3. Loads both the training and test datasets, keeping only those columns which
   reflect a mean or standard deviation
4. Loads the activity and subject data for each dataset, and merges those
   columns with the dataset
5. Merges the two datasets
6. Converts the `activity` and `subject` columns into factors
7. Creates a tidy dataset that consists of the average (mean) value of each
   variable for each subject and activity pair.

## Run

Install R and the `reshape2` package. Install the package in an R console:

```r
install.packages("reshape2")
```

Then run from the repository root:

```powershell
Rscript .\run_analysis.R
```

The script downloads the original course dataset if necessary and writes `tidy.txt` in the current directory, replacing any existing file with that name. It selects feature names containing lowercase `mean` or `std`, including `meanFreq` features. See [CodeBook.md](CodeBook.md) for the output fields. The dataset, archive, and generated output are not committed.

The first run requires internet access unless the dataset directory or archive is already present. The underlying [Human Activity Recognition Using Smartphones dataset](https://archive.ics.uci.edu/dataset/240/human+activity+recognition+using+smartphones) is from the UCI Machine Learning Repository; consult its source for attribution and reuse terms.

## Tests

Run the small fixture tests from the repository root without downloading the dataset:

```powershell
Rscript .\tests\test_analysis.R
```

## License

The project's original code and documentation are available under the [MIT License](LICENSE). The external dataset is not included and has its own attribution and reuse terms.
