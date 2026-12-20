#!/bin/bash

#CONFIG
user="ryan"

mnt1="/mnt/backup_int1"
mnt2="/mnt/syncthing"
remote_name="gdrive"
remote="$remote_name:backup_gkserver"
trashdir="$remote_name:/rclone_trash/$(date +%m-%d-%Y)"

logdir="/home/$user/logs"
logdest="gdrive_gkserver_backup.log"

config="/home/$user/.config/rclone/rclone.conf"
rclone_flags="--fast-list --progress --transfers 8 --checkers 16 --drive-chunk-size 64M --tpslimit 10 --tpslimit-burst 10"

#SETUP LOGS
mkdir -p $logdir
echo $(date) >> $logdir/$logdest
echo "" >> $logdir/$logdest

#verify mnt1 is mounted, exit if not
if grep -qs " $mnt1 " /proc/mounts; then
    echo "$mnt1 mounted" >> $logdir/$logdest
else
    echo "$mnt1 not mounted" >> $logdir/$logdest
    exit 1
fi

#verify mnt2 is mounted, exit if not
if grep -qs " $mnt2 " /proc/mounts; then
    echo "$mnt2 mounted" >> $logdir/$logdest
else
    echo "$mnt2 not mounted" >> $logdir/$logdest
    exit 1
fi

#SYNC
    #docker-data
rclone sync "$mnt1/docker_data" "$remote/docker_data" \
--config="$config" $rclone_flags --backup-dir "$trashdir" 2>&1 | tee -a "$logdir/$logdest"

    #other-backups
rclone sync "$mnt1/other_backups" "$remote/other_backups" \
--config="$config" $rclone_flags --backup-dir "$trashdir" 2>&1 | tee -a "$logdir/$logdest"

    #archives
rclone sync "$mnt1/library_backup/archives" "$remote/archives" \
--config="$config" $rclone_flags --backup-dir "$trashdir" 2>&1 | tee -a "$logdir/$logdest"

    #music
rclone sync "$mnt1/library_backup/music" "$remote/music" \
--config="$config" $rclone_flags --backup-dir "$trashdir" 2>&1 | tee -a "$logdir/$logdest"

    #syncthing
rclone sync "$mnt2/" "$remote/syncthing" \
--config="$config" $rclone_flags --backup-dir "$trashdir" 2>&1 | tee -a "$logdir/$logdest"

#FINALIZE LOGS
echo "" >> $logdir/$logdest
echo $(date) >> $logdir/$logdest
echo "----------" >> $logdir/$logdest