# End-to-end fixture test: Rscript tests/test_fixture.R
# Uses a fresh output directory and checks explicit expected totals.
source('R/validate.R')
run <- function(region) {
  config <- tempfile(fileext='.csv'); out <- tempfile('fixture-')
  on.exit(unlink(c(config,out),recursive=TRUE),add=TRUE)
  write.csv(data.frame(region=region),config,row.names=FALSE)
  status <- system2(file.path(R.home('bin'),'Rscript'),c('run.R','data/customers.csv',shQuote(config),shQuote(out)))
  stopifnot(status==0L)
  summary <- read.csv(file.path(out,'run_summary.csv'))
  stopifnot(summary$input_rows==1050,summary$delivered==(if(region=='IL') 500 else 200),
            summary$excluded==(if(region=='IL') 500 else 800),summary$quarantined==50)
  quality <- read.csv(file.path(out,'quality_summary.csv'))
  defects <- quality[quality$reason %in% c('missing_id','duplicate_id','invalid_region','invalid_status','invalid_consent'),]
  stopifnot(nrow(defects)==5,all(defects$Freq==10))
  checks <- read.csv(file.path(out,'test_results.csv'))
  stopifnot(nrow(checks)==10,all(checks$result=='PASS'))
  delivery <- read.csv(file.path(out,'customer_delivery.csv'))
  expected_ids <- if(region=='IL') sprintf('C%04d',101:600) else sprintf('C%04d',601:800)
  stopifnot(identical(delivery$customer_id,expected_ids))
  # Deliberate bad delivery: duplicate an ID. Acceptance must fail.
  raw <- read.csv('data/customers.csv',colClasses='character',na.strings=NULL)
  raw$row_id <- as.integer(raw$row_id)
  campaign <- data.frame(region=region)
  classified <- reference(raw,campaign)
  bad <- rbind(delivery,delivery[1,])
  stopifnot(any(validate(raw,classified,bad,campaign)$result=='FAIL'))
}
run('IL'); run('WI')
cat('Fixture and negative tests passed for both campaign regions.\n')
