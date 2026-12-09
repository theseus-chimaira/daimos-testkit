.PHONY: record-cut-repack-v182
record-cut-repack-v182:
	$(MKDSK) -n 4 -m clean -p $(IMAGE_BOOT_WORDS) -o $(DISK_DIR) --d6fs-layout --logstore-blocks $(D6FS_LOGSTORE_BLOCKS) --swap-tail-blocks $(D6FS_SWAP_TAIL_BLOCKS) --spare-blocks $(D6FS_SPARE_BLOCKS) --member-sectors 0130000,0130000,0130000,0130000
	$(MKD6FS) -n 4 -d $(DISK_DIR) $(D6FS_ROOT_ARGS)
	$(LOGSTORE) -n 4 -d $(DISK_DIR) --init
