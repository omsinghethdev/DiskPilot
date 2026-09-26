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



partition_list(){
    local disk_name="$1"
    
}