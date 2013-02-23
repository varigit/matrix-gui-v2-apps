#!/bin/sh

DATAFILE=/home/root/rnddata
OUTFILE=/home/root/OpenSSLEncDecResults.txt
ERRFILE=/home/root/timeResults.txt

CRYPTOMOD=/lib/modules/2.6.37/kernel/crypto/ocf/cryptodev.ko
OCFMOD=/lib/modules/2.6.37/crypto/ocf/ocf_omap3_cryptok.ko

OPENSSL=/usr/bin/openssl

CRYPTOTYPE=aes-256-cbc

echo -e "\nRunning OpenSSL Encryption Decryption (${CRYPTOTYPE})"

if [ ! -r $DATAFILE ]
then
	echo "Creating 10M random data file ($DATAFILE)"
	dd if=/dev/urandom of=$DATAFILE bs=1048576 count=10
fi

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

## Encrypt
time -v $OPENSSL enc -${CRYPTOTYPE} -salt -in $DATAFILE -out $DATAFILE.enc -pass pass:crypto 2> $ERRFILE
echo "Encrypting 10M file"
egrep 'User|System|Percent|Elapsed' $ERRFILE

## Decrypt
time -v $OPENSSL enc -d -${CRYPTOTYPE} -in $DATAFILE.enc  -pass pass:crypto > $DATAFILE.dec 2> $ERRFILE
echo "Decrypting 10M file"
egrep 'User|System|Percent|Elapsed' $ERRFILE





echo -e "\n$DATAFILE=original file"
echo -e "$DATAFILE.enc=encrypted file"
echo -e "$DATAFILE.dec=decrypted file\n"
ls -l $DATAFILE $DATAFILE.enc $DATAFILE.dec

echo "Decrypted file is now being compared to the original"
echo -e "Please wait...\n"

diff $DATAFILE $DATAFILE.dec
if [ `echo $?` = "0" ]
then
	echo "### diff of $DATAFILE and $DATAFILE.dec"
	echo -e "indicates that they are the same\n"
else
	echo "### diff of $DATAFILE and $DATAFILE.dec"
	echo "indicates that they are the different!!  This should not ever happen!!"
fi


