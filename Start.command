#!/bin/bash
cd "$(dirname "$0")" || exit 1
bash ./start.sh || { echo '请把上面的报错和 README 一起交给助手排查。'; read -r -p '按回车关闭…'; exit 1; }
