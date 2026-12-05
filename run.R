# Usage: Rscript run.R [input_csv] [campaign_csv] [new_output_directory]
# Requires DBI and RSQLite. Run from repository root.
source('R/validate.R')
args <- commandArgs(trailingOnly=TRUE)
if (length(args)>3L) stop('Expected at most three arguments')
input <- if(length(args)>=1) args[1] else 'data/customers.csv'
config <- if(length(args)>=2) args[2] else 'data/campaign.csv'
out <- if(length(args)>=3) args[3] else 'outputs'
read_text <- function(path) read.csv(path,colClasses='character',na.strings=NULL,check.names=FALSE,fill=FALSE)
main <- function() {
  if (file.exists(out)) stop('Output path already exists; choose a fresh directory')
  raw <- read_text(input); campaign <- read_text(config)
  if (!identical(names(raw),c('row_id','customer_id','region','status','consent')) || nrow(raw)==0L) stop('Invalid source schema or empty input')
  if (anyNA(raw) || any(!grepl('^[1-9][0-9]*$',raw$row_id))) stop('Invalid row IDs or missing CSV fields')
  raw$row_id <- suppressWarnings(as.integer(raw$row_id))
  if (anyNA(raw$row_id) || anyDuplicated(raw$row_id)) stop('Row IDs must be unique positive integers')
  if (!identical(names(campaign),'region') || nrow(campaign)!=1L || !campaign$region %in% c('IL','WI','IN')) stop('Invalid campaign configuration')
  con <- DBI::dbConnect(RSQLite::SQLite(),':memory:')
  on.exit(DBI::dbDisconnect(con),add=TRUE)
  DBI::dbWriteTable(con,'source_rows',raw)
  DBI::dbWriteTable(con,'campaign',campaign)
  sql <- paste(readLines('sql/classify.sql',warn=FALSE),collapse='\n')
  classified <- DBI::dbGetQuery(con,sql)
  delivery <- classified[classified$disposition=='delivered',c('customer_id','region')]
  tests <- validate(raw,classified,delivery,campaign)
  print(tests,row.names=FALSE)
  if (any(tests$result!='PASS')) stop('Acceptance checks failed; no delivery published')
  # Stage outputs together; publish only once all writes succeed.
  parent <- dirname(out); dir.create(parent,recursive=TRUE,showWarnings=FALSE)
  stage <- tempfile('delivery-',tmpdir=parent); dir.create(stage)
  on.exit(unlink(stage,recursive=TRUE),add=TRUE)
  write <- function(x,name) write.csv(x,file.path(stage,name),row.names=FALSE,na='')
  write(delivery,'customer_delivery.csv')
  write(classified[,c('row_id','reason','disposition')],'row_audit.csv')
  write(classified[classified$disposition=='quarantined',c('row_id','reason')],'quarantine.csv')
  write(as.data.frame(table(reason=classified$reason)),'quality_summary.csv')
  write(tests,'test_results.csv')
  write(data.frame(input_rows=nrow(raw),delivered=nrow(delivery),excluded=sum(classified$disposition=='excluded'),quarantined=sum(classified$disposition=='quarantined'),status='PASS'),'run_summary.csv')
  if (!file.rename(stage,out)) stop('Could not publish output directory')
  cat('Delivery published:',out,'\n')
}
main()
