#!/bin/bash

PART_1="/dev/nvme0n1p1"
PART_2="/dev/nvme0n1p3"
POINT_MNT1="/media/johary/memoire"
POINT_MNT2="/data"

declare -i indice
#on suppose qu'il y a dejas les dossier /data et /home

add_fstab(){
	echo "$PART_1	$POINT_MNT1	ext4	defaults,usrquota,grpquota	0	2" >> /etc/fstab
#	echo "$PART_2	$POINT_MNT2	ext4	defaults,usrquota,grpquota	0	2" >> /etc/fstab
}

take_user(){
	nom=$(awk 'FS=":" {if ( $3 >= 1000 && $3 < 60000) print $1}' /etc/passwd)
	group=$(awk 'FS=":" { if ( $3 >=1000 && $3 < 60000) print $1}' /etc/group)
}

active_quota(){
	quotacheck -cugm $POINT_MNT1
#	quotacheck -cugm $POINT_MNT2
	quotaon $POINT_MNT1
#	quotaon $POINT_MNT2
}

add_quota(){
	for i in $nom
	do
		setquota $i 500000 700000 0 0 $POINT_MNT1
#		setquota $i 0 0 500 700 $POINT_MNT2
	done
	for i in $goup
	do
		setquota -g $i 1000000 1500000 0 0 $POINT_MNT1
#		setquota -g $i 0 0 10000 15000 $POINT_MNT2
	done
}

remontage(){
	systemctl daemon-reload
	mount -o remount $POINT_MNT1
#	mount -o remount $POINT_MNT2
}

add_cron(){
	(crontab -l ; echo "0 17 * * 6 $(pwd)/quota.sh") | crontab -
}

message(){
	depasse=$(repquota $POINT_MNT1 | grep "+")
	if [ -z $depasse ]
	then
		user_pass=$(repquota /media/johary/memoire/ | grep "+" | awk '{print $1}')
		for i in $user_pass
		do
			echo "vous avez depasser le quota!!!" | mail -s "**avertissement**" $i
		done
	fi
}

main(){
	verif=$( crontab -l | grep -i "quota.sh" )
	if [ -z $verif ]
	then
		add_cron
		add_fstab
		remontage
		active_quota
	fi
	take_user
	add_quota
	message
}
main
