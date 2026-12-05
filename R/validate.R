# Independent reference implementation and delivery acceptance checks in base R.
reference <- function(raw, campaign) {
  x <- raw[order(raw$row_id),]
  id <- trimws(x$customer_id,whitespace=' '); region <- toupper(trimws(x$region,whitespace=' '))
  status <- toupper(trimws(x$status,whitespace=' ')); consent <- trimws(x$consent,whitespace=' ')
  reason <- rep('eligible',nrow(x))
  # Apply lower priority rules first, then overwrite with higher priority.
  reason[region != campaign$region | status != 'ACTIVE' | consent != '1'] <- 'not_eligible'
  reason[!consent %in% c('0','1')] <- 'invalid_consent'
  reason[!status %in% c('ACTIVE','INACTIVE')] <- 'invalid_status'
  reason[!region %in% c('IL','WI','IN')] <- 'invalid_region'
  reason[duplicated(id)] <- 'duplicate_id'
  reason[id == ''] <- 'missing_id'
  data.frame(row_id=x$row_id,customer_id=id,region=region,reason=reason,
             disposition=ifelse(reason=='eligible','delivered',ifelse(reason=='not_eligible','excluded','quarantined')),
             stringsAsFactors=FALSE)
}
validate <- function(raw, classified, delivery, campaign) {
  expected <- reference(raw,campaign)
  expected_delivery <- expected[expected$disposition=='delivered',c('customer_id','region')]
  rownames(expected_delivery) <- NULL
  rownames(delivery) <- NULL
  same <- function(a,b) isTRUE(all.equal(a,b,check.attributes=FALSE))
  checks <- c(
    source_row_count=nrow(classified)==nrow(raw),
    source_row_identity=identical(as.integer(classified$row_id),sort(as.integer(raw$row_id))),
    one_disposition_per_row=all(classified$disposition %in% c('delivered','excluded','quarantined')),
    independent_rule_match=same(classified,expected),
    delivery_count=nrow(delivery)==sum(classified$disposition=='delivered'),
    unique_customer_ids=anyDuplicated(delivery$customer_id)==0L,
    no_missing_ids=all(!is.na(delivery$customer_id) & nzchar(delivery$customer_id)),
    target_region_only=all(delivery$region==campaign$region),
    approved_schema=identical(names(delivery),c('customer_id','region')),
    exact_delivery_match=same(delivery,expected_delivery)
  )
  data.frame(test=names(checks),result=ifelse(!is.na(checks) & checks,'PASS','FAIL'),row.names=NULL)
}
