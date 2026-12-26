#!/bin/bash
# 사용법: bash report.sh [로그 파일]
set -eu
export LC_ALL=C
awk '
$4 ~ /^CPU:[0-9]+(\.[0-9]+)?%$/ && $5 ~ /^MEM:[0-9]+(\.[0-9]+)?%$/ && $6 ~ /^DISK_USED:[0-9]+%$/ {
 n++
 for(i=4;i<=6;i++){
   split($i,p,":"); name[i]=p[1]; x=p[2]+0; sum[i]+=x
   if(n==1 || x<lo[i]) lo[i]=x
   if(n==1 || x>hi[i]) hi[i]=x
 }
}
END{
 if(!n){print "No valid samples";exit 1}
 printf "Samples: %d\n",n
 for(i=4;i<=6;i++) printf "%s  avg %.2f%%  min %.2f%%  max %.2f%%\n",name[i],sum[i]/n,lo[i],hi[i]
}' "${1:-/var/log/agent-app/monitor.log}"
