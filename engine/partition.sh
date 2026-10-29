SCRIPT_DIR=$(dirname "${BASH_SOURCE[0]}")
source ${SCRIPT_DIR}/../lib/log.sh
source ${SCRIPT_DIR}/../lib/json.sh

# Description:Checks whether the given partition exists
# Arguments:
# $1 - partition name e.g(sda1, sda2)
# Returns: 0 if partition exist, 1 otherwise . Also emits JSON via json_success/json_error.
# Notes:Uses -b block device test . When called internally by other function (e.g partition_info), uses the raw -b test directly insted to avoid duplicate JSON output - same pattern as dist_exists()

partition_exists(){
    local partition_name="$1"
    if [ -b "/dev/$partition_name" ]; then
        log "INFO" "partition" "Partition $partition_name exist"
        local data=$(json_obj_create "partition" "${partition_name}" "exist" "true")
        json_success "${data}"
        return 0
    else
        log "WARN" "partition" "Partition $partition_name doesn't exist"
        json_error "invalid-partition" "Partition $partition_name doesn't exist"
        return 1
    fi
}

# Description:Lists the partition of existing disk
# Arguments:
# $1 - disk name e.g(sda,sdb)
# Returns: 0 if partition exists, 1 otherwise. Also emits JSON via json_success/json_error
# Notes: Uses the raw -b test instead of calling disk_exists(), to avoid duplicate JSON output. A dist with no partitions is a valid state : lsblk gives children as null, so we return partitions [] as success.

partition_list(){
    local disk_name="$1"
    if [ -b "/dev/$disk_name" ]; then
        log "INFO" "partition" "Listing partitions for disk $disk_name"
        local partition_names="[]"
        local count=$(lsblk -J "/dev/$disk_name" | jq -r ".blockdevices[0].children | length")
        if [ "${count}" -eq 0 ]; then
            log "INFO" "partition" "No partition for the disk $disk_name available"
 
        else
            partition_names=$(lsblk -J "/dev/$disk_name" | jq -r "[.blockdevices[0].children[].name]")
        fi
            local data=$(json_obj_create "disk" "${disk_name}" "partitions" "${partition_names}")
            json_success "${data}"
        return 0 
    else
        log "WARN" "partition" "Disk $disk_name doesn't exist"
        json_error "invalid-disk" "Disk $disk_name doesn't exist"
        return 1 
    fi
}

# Description:Gives the information about the  partition
# Arguments: $1 - partition name
# Returns: JSON on stdout. Success: json_success with partiton data, exit 0. Failure: json_error, exit 1
# Notes:

partition_information(){
    local partition="$1"

    if [ -z "${partition}" ]; then
        log "WARN" "partition" "No argument passed"
        json_error "invalid-partition" "No argument entered"
        return 1
    fi

    if [ -b "/dev/$partition" ] && [ "$(lsblk -dn -o TYPE "/dev/$partition")" = "part" ]; then
        local info
        info=$(lsblk -J -d  -o NAME,SIZE,FSTYPE,TYPE,MOUNTPOINT,UUID,PARTUUID /dev/$partition | jq  '.blockdevices[0]')
            if [ -z "${info}" ]; then
                log "INFO" "partiton" "Information is empty"
                json_error "invalid-info" "INFO is not available"
                return 1
            else
                log "INFO" "partition" "Partition $partition data found"
                json_success "${info}"
                return 0
            fi
    else
        log "WARN" "partition" "Partition $partition doesn't exist"
        json_error "invalid-partition" "Partition $partition doesn't exist"
        return 1
    fi
    
     
}
