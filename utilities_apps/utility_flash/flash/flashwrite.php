<html>
<head>
<meta http-equiv="content-type" content="text/html; charset=utf-8" />

<link rel="stylesheet" type="text/css" href="/css/fonts-min.css">
<link rel='stylesheet' type='text/css' href='/css/global.css'>

</head>

<body>
<div id='wrapper'><div id='logo'><h1>Flash Write</h1>
</div><div id='header'><div id='menu'><ul>
</ul></div></div></div>
<div id='page'>

<?php
	$partition = $_POST['mtd_partition'];
	$data_tmp_file = $_FILES['datafile']['tmp_name'];
	//shell_exec("cp $data_tmp_file ./data.bin");

	$mtddevname = shell_exec("(cat /proc/mtd | awk 'NR < 4' | awk -v pat=\"$partition\" '$0 ~ pat {printf $1}' | sed 's/://')");
	$mtddev = "/dev/".$mtddevname;
	$fsize = $_FILES['datafile']['size'];

	if ($fsize == 0) {
		echo "<p>Bad Input file ...</p>";
	} elseif ($mtddevname == "") {
		echo "<p>Could not find Nand partition for $partition ...</p>";
	} else {
		$mtdsz = shell_exec("cat /proc/mtd | awk 'NR < 4' | awk -v pat=\"$partition\" '$0 ~ pat {printf $2}'");
		$mtdsz = "0x".$mtdsz;
		if ($fsize > $mtdsz) {
			echo "<p>Input File too large (File Size=$fsize, MTD Size=$mtdsz)</p>";
		} else {
			echo "<p>Erasing mtd device $mtddev ...</p>";
			shell_exec("flash_eraseall -q $mtddev");

			echo "<p>Writing $mtdsz bytes to $mtddev ...</p>";
			shell_exec("nandwrite -q $mtddev $data_tmp_file -p");
		}
	}
?>

<div style='clear: both;'>&nbsp;</div>
</div>
<div id='footer'><p id='legal'>( c ) 2015 Texas Instruments Incorporated&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;</p></div>
</body>
</html>
