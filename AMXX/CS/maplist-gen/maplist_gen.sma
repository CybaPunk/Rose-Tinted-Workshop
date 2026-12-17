/*
 * Map List Generator 1.0 - CybaPunk
 * Based on Random Mapcycle 2.1, with no shuffle.
 *
 * Once per server startup: scans maps/ for .bsp files, removes
 * duplicates, sorts A-Z (ignoring case), and rewrites mapcycle.txt.
 * The first run backs up the original mapcycle.txt to mapcycle_backup.txt.
 * New maps uploaded to maps/ are added on the next restart.
 */

#include <amxmodx>

#define MAPS_DIR     "maps"
#define CYCLE_FILE   "mapcycle.txt"
#define BACKUP_FILE  "mapcycle_backup.txt"
#define MAX_MAPS     2048

new g_maps[MAX_MAPS][32]
new g_count

public plugin_precache()
{
	new pDone = register_cvar("mlg_done", "0")
	if (get_pcvar_num(pDone))
		return
	set_pcvar_num(pDone, 1)

	backup_cycle()

	if (!scan_maps())
	{
		log_amx("[MLG] No maps found in %s/ - mapcycle.txt left alone.", MAPS_DIR)
		return
	}

	sort_maps()

	if (!write_cycle())
	{
		log_amx("[MLG] Couldn't write %s - check file permissions.", CYCLE_FILE)
		return
	}

	log_amx("[MLG] Wrote %d maps (A-Z) to %s. First: %s", g_count, CYCLE_FILE, g_maps[0])
}

public plugin_init()
{
	register_plugin("Map List Generator", "1.0", "CybaPunk")
}

scan_maps()
{
	new file[64], map[32], len
	new dir = open_dir(MAPS_DIR, file, charsmax(file))
	if (!dir) return 0

	g_count = 0

	do
	{
		len = strlen(file)
		if (len <= 4 || !equali(file[len - 4], ".bsp"))
			continue

		file[len - 4] = 0
		copy(map, charsmax(map), file)

		if (is_duplicate(map) || !is_map_valid(map))
			continue

		copy(g_maps[g_count++], charsmax(g_maps[]), map)
	}
	while (g_count < MAX_MAPS && next_file(dir, file, charsmax(file)))

	close_dir(dir)

	if (g_count >= MAX_MAPS)
		log_amx("[MLG] Hit MAX_MAPS (%d) - raise it and recompile.", MAX_MAPS)

	return g_count
}

is_duplicate(const map[])
{
	for (new i = 0; i < g_count; i++)
		if (equali(g_maps[i], map))
			return 1
	return 0
}

// Insertion sort, case-insensitive A-Z
sort_maps()
{
	new tmp[32], j
	for (new i = 1; i < g_count; i++)
	{
		copy(tmp, charsmax(tmp), g_maps[i])
		j = i - 1
		while (j >= 0 && strcmp(g_maps[j], tmp, 1) > 0)
		{
			copy(g_maps[j + 1], charsmax(g_maps[]), g_maps[j])
			j--
		}
		copy(g_maps[j + 1], charsmax(g_maps[]), tmp)
	}
}

write_cycle()
{
	new fp = fopen(CYCLE_FILE, "wt")
	if (!fp) return 0

	for (new i = 0; i < g_count; i++)
	{
		fputs(fp, g_maps[i])
		fputs(fp, "^n")
	}

	fclose(fp)
	return 1
}

backup_cycle()
{
	if (file_exists(BACKUP_FILE) || !file_exists(CYCLE_FILE))
		return

	new src = fopen(CYCLE_FILE, "rt")
	if (!src) return
	new dst = fopen(BACKUP_FILE, "wt")
	if (!dst) { fclose(src); return; }

	new line[128]
	while (!feof(src))
	{
		fgets(src, line, charsmax(line))
		fputs(dst, line)
	}

	fclose(src)
	fclose(dst)
	log_amx("[MLG] Backed up original %s to %s", CYCLE_FILE, BACKUP_FILE)
}
