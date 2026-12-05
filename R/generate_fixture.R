# Run from the repository root: Rscript R/generate_fixture.R
n <- 1000L
base <- data.frame(row_id=seq_len(n), customer_id=sprintf('C%04d',seq_len(n)),
                   region=c(rep('IL',600),rep('WI',200),rep('IN',200)),
                   status=c(rep('INACTIVE',50),rep('ACTIVE',950)),
                   consent=ifelse(seq_len(n) %in% 51:100,'0','1'))
extra <- base[1:50,]
extra$row_id <- 1001:1050
extra$customer_id <- sprintf('C%04d',1001:1050)
extra$region <- 'IL'; extra$status <- 'ACTIVE'; extra$consent <- '1'
extra$customer_id[1:10] <- base$customer_id[101:110]
extra$customer_id[11:20] <- ''
extra$region[21:30] <- 'XX'
extra$status[31:40] <- 'UNKNOWN'
extra$consent[41:50] <- '9'
write.csv(rbind(base,extra),'data/customers.csv',row.names=FALSE,na='')
