if (!requireNamespace("reshape2", quietly = TRUE)) {
  stop("Package 'reshape2' is required. Install it with install.packages('reshape2').")
}

filename <- "getdata_dataset.zip"

## Download and unzip the dataset:
if (!dir.exists("UCI HAR Dataset")) {
  if (!file.exists(filename)) {
    fileURL <- "https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip"
    temporary <- tempfile(pattern = ".har-download-", tmpdir = ".", fileext = ".zip")
    tryCatch({
      result <- download.file(fileURL, temporary, mode = "wb")
      if (result != 0 || !file.exists(temporary)) stop("Dataset download failed.")
      if (!file.rename(temporary, filename)) stop("Could not save the downloaded dataset archive.")
    }, finally = unlink(temporary))
  }
  unzip(filename)
}

requiredFiles <- file.path("UCI HAR Dataset", c(
  "activity_labels.txt", "features.txt", "train/X_train.txt",
  "train/Y_train.txt", "train/subject_train.txt", "test/X_test.txt",
  "test/Y_test.txt", "test/subject_test.txt"
))
missingFiles <- requiredFiles[!file.exists(requiredFiles)]
if (length(missingFiles) > 0) {
  stop("Dataset is incomplete; missing: ", paste(missingFiles, collapse = ", "))
}

# Load activity labels + features
activityLabels <- read.table("UCI HAR Dataset/activity_labels.txt")
activityLabels[,2] <- as.character(activityLabels[,2])
features <- read.table("UCI HAR Dataset/features.txt")
features[,2] <- as.character(features[,2])

# Extract only the data on mean and standard deviation
featuresWanted <- grep(".*mean.*|.*std.*", features[,2])
featuresWanted.names <- features[featuresWanted,2]
featuresWanted.names = gsub('-mean', 'Mean', featuresWanted.names)
featuresWanted.names = gsub('-std', 'Std', featuresWanted.names)
featuresWanted.names <- gsub('[-()]', '', featuresWanted.names)
if (length(featuresWanted) == 0 || anyDuplicated(featuresWanted.names)) {
  stop("Selected feature names are missing or duplicated.")
}


# Load the datasets
train <- read.table("UCI HAR Dataset/train/X_train.txt")[featuresWanted]
trainActivities <- read.table("UCI HAR Dataset/train/Y_train.txt")
trainSubjects <- read.table("UCI HAR Dataset/train/subject_train.txt")
if (nrow(train) != nrow(trainActivities) || nrow(train) != nrow(trainSubjects)) {
  stop("Training measurements, activities, and subjects have different row counts.")
}
train <- cbind(trainSubjects, trainActivities, train)

test <- read.table("UCI HAR Dataset/test/X_test.txt")[featuresWanted]
testActivities <- read.table("UCI HAR Dataset/test/Y_test.txt")
testSubjects <- read.table("UCI HAR Dataset/test/subject_test.txt")
if (nrow(test) != nrow(testActivities) || nrow(test) != nrow(testSubjects)) {
  stop("Test measurements, activities, and subjects have different row counts.")
}
test <- cbind(testSubjects, testActivities, test)

# merge datasets and add labels
allData <- rbind(train, test)
colnames(allData) <- c("subject", "activity", featuresWanted.names)

# turn activities & subjects into factors
allData$activity <- factor(allData$activity, levels = activityLabels[,1], labels = activityLabels[,2])
if (anyNA(allData$activity)) stop("Dataset contains unknown activity labels.")
allData$subject <- as.factor(allData$subject)

allData.melted <- reshape2::melt(allData, id = c("subject", "activity"))
allData.mean <- reshape2::dcast(allData.melted, subject + activity ~ variable, mean)

write.table(allData.mean, "tidy.txt", row.names = FALSE, quote = FALSE)