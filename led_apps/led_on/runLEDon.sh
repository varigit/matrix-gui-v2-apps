board_model=$(tr -d '\0' </proc/device-tree/model)

if [[ $board_model == *"AM642 EVM"* ]]
then
    gpio_number=504
elif [[ $board_model == *"AM642 SK"* ]]
then
    gpio_number=409
else
    exit
fi

echo $gpio_number > /sys/class/gpio/export

echo out > /sys/class/gpio/gpio$gpio_number/direction

echo 1 > /sys/class/gpio/gpio$gpio_number/value

echo $gpio_number > /sys/class/gpio/unexport