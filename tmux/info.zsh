#!/bin/zsh
function cpu() {
  awk -v OFMT='%.3g' '$1 == "cpu" {print(100*($2+$4)/($2+$4+$5))}' /proc/stat
}
function mem() {
  free | grep Mem | awk -v OFMT='%.4g' '{print(100*($3/$2))}'
}
function ipv4() {
  hostname -I | tr ' ' '\n' | grep -v ':' | tr '\n' ' '
}
if [[ "$1" == "ipv4" ]]; then
  ipv4
else
  echo "$(cpu)%] $(mem)%]"
fi


