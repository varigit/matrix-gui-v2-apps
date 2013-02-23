#!/bin/sh

CRYPTOMOD=/lib/modules/2.6.37/kernel/crypto/ocf/cryptodev.ko
OCFMOD=/lib/modules/2.6.37/crypto/ocf/ocf_omap3_cryptok.ko


OPENSSL=/usr/bin/openssl

if [ -r $OPENSSL ]
then
    $OPENSSL version
else
    echo "Unable to find OpenSSL"
    exit 1
fi

cat /proc/cpuinfo | grep OMAP3 > /dev/null 2> /dev/null
if [ `echo $?` = "0" ]
then
    export CPU=OMAP3
else
    export CPU=other
fi

if [ $CPU = "OMAP3" ]
then

    # Determine if we should try to us HW accelerated crypto
    use_hw_crypto="0"

    # Check to see if cryptodev is enabled
    ls -l /dev/crypto > /dev/null 2> /dev/null
    cryptodev_enabled=`echo $?`

    # Check to see if omap3crypto has already been enabled
    lsmod | grep ocf_omap3_cryptok > /dev/null
    omap3crypto_enabled=`echo $?`

    # Check for /dev/crypto or for cryptodev kernel module
    if [  $cryptodev_enabled = "0"  -o  -r $CRYPTOMOD  ]
    then
        use_hw_crypto="1"
    else
        echo "Could not find cryptodev.ko"
    fi

    if [ $use_hw_crypto = "1" ]
    then

        # Check to see if module is installed already or if it is avaliable to
        # install
        if  [ $omap3crypto_enabled = "0" -o -r $OCFMOD ]
        then
            use_hw_crypto="1"
        else
            echo "Could not find ocf_omap3_cryptok.ko"
            use_hw_crypto="0"
        fi
    fi

    if [ $use_hw_crypto = "1" ]
    then
        # Only try to install module if it isn't already enabled
        if [ $cryptodev_enabled = "1" ]
        then
            insmod $CRYPTOMOD
            if [ `echo $?` = "1" ]
            then
                echo "Failed to install crytodev module"
                use_hw_crypto="0"
            else
                echo "Installed crytodev module"
            fi
        else
            echo "Crytodev is already being used"
        fi
    fi

    if [ $use_hw_crypto = "1" ]
    then
        # Only try to install module if it isn't already enabled
        if [ $omap3crypto_enabled = "1" ]
        then
            insmod $OCFMOD ocf_omap3_crypto_dma=1 > /dev/null 2> /dev/null
            if [ `echo $?` = "1" ]
            then
                echo "Failed to install ocf_omap3_cryptok module"
                echo "Removing crytodev module"
                rmmod $CRYPTOMOD > /dev/null 2> /dev/null
                use_hw_crypto="0"
            else
                echo "Installed ocf_omap3_cryptok module"
            fi
        else
            echo "Ocf_omap3_cryptok module has already been installed"
        fi
    fi

    if [ $use_hw_crypto = "1" ]
    then
        echo "Enable hardware accelerated cryptos"
    else
        echo "Using software based cryptos"
    fi
fi

echo "################################"
echo "Running OpenSSL Speed tests.  "
echo "There are 7 tests and each takes 15 seconds..."
echo

TEMP=/home/root/temp

echo "Running aes-128-cbc test.  Please Wait..."
time -v $OPENSSL speed -evp aes-128-cbc -engine cryptodev > $TEMP 2>&1
egrep 'Doing|User|System|Percent|Elapsed' $TEMP

echo "Running aes-192-cbc test.  Please Wait..."
time -v $OPENSSL speed -evp aes-192-cbc -engine cryptodev > $TEMP 2>&1
egrep 'Doing|User|System|Percent|Elapsed' $TEMP

echo "Running aes-256-cbc test.  Please Wait..."
time -v $OPENSSL speed -evp aes-256-cbc -engine cryptodev > $TEMP 2>&1
egrep 'Doing|User|System|Percent|Elapsed' $TEMP

echo "Running des-cbc test.  Please Wait..."
time -v $OPENSSL speed -evp des-cbc -engine cryptodev > $TEMP 2>&1
egrep 'Doing|User|System|Percent|Elapsed' $TEMP

echo "Running des3 test.  Please Wait..."
time -v $OPENSSL speed -evp des3 -engine cryptodev > $TEMP 2>&1
egrep 'Doing|User|System|Percent|Elapsed' $TEMP

echo "Running sha1 test.  Please Wait..."
time -v $OPENSSL speed -evp sha1 -engine cryptodev > $TEMP 2>&1
egrep 'Doing|User|System|Percent|Elapsed' $TEMP

echo "Running md5 test.  Please Wait..."
time -v $OPENSSL speed -evp md5 -engine cryptodev > $TEMP 2>&1
egrep 'Doing|User|System|Percent|Elapsed' $TEMP

rm $TEMP
