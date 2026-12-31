run_tests <- function() {
  script <- normalizePath("run_analysis.R", mustWork = TRUE)
  original <- getwd()
  temporary <- tempfile("har-fixture-")
  dir.create(temporary)
  on.exit({
    setwd(original)
    unlink(temporary, recursive = TRUE)
  })
  setwd(temporary)
  dir.create("UCI HAR Dataset/train", recursive = TRUE)
  dir.create("UCI HAR Dataset/test", recursive = TRUE)
  writeLines(c("1 WALKING", "2 SITTING"), "UCI HAR Dataset/activity_labels.txt")
  writeLines(c(
    "1 tBodyAcc-mean()-X",
    "2 tBodyAcc-std()-X",
    "3 fBodyAcc-meanFreq()-X",
    "4 tBodyAcc-max()-X"
  ), "UCI HAR Dataset/features.txt")
  writeLines(c("1 2 3 90", "3 4 5 90", "10 20 30 90"), "UCI HAR Dataset/train/X_train.txt")
  writeLines(c("1", "1", "2"), "UCI HAR Dataset/train/Y_train.txt")
  writeLines(c("1", "1", "2"), "UCI HAR Dataset/train/subject_train.txt")
  writeLines(c("5 6 7 90", "14 24 34 90"), "UCI HAR Dataset/test/X_test.txt")
  writeLines(c("1", "2"), "UCI HAR Dataset/test/Y_test.txt")
  writeLines(c("1", "2"), "UCI HAR Dataset/test/subject_test.txt")

  source(script, local = new.env())
  result <- read.table("tidy.txt", header = TRUE)
  stopifnot(
    nrow(result) == 2,
    identical(names(result), c("subject", "activity", "tBodyAccMeanX", "tBodyAccStdX", "fBodyAccMeanFreqX")),
    result$tBodyAccMeanX[result$subject == 1] == 3,
    result$tBodyAccStdX[result$subject == 1] == 4,
    result$fBodyAccMeanFreqX[result$subject == 2] == 32
  )

  writeLines("1", "UCI HAR Dataset/train/subject_train.txt")
  error <- tryCatch({
    source(script, local = new.env())
    NULL
  }, error = identity)
  stopifnot(inherits(error, "error"), grepl("different row counts", conditionMessage(error)))
  cat("Fixture aggregation and mismatched input tests passed.\n")
}

run_tests()
