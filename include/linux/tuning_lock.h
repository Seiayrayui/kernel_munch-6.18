/* SPDX-License-Identifier: GPL-2.0 */
#ifndef _LINUX_TUNING_LOCK_H
#define _LINUX_TUNING_LOCK_H

#include <linux/sched.h>
#include <linux/string.h>

/*
 * ROM daemons (mi_thermald, the power/thermal HALs, perf daemons and
 * init tuning scripts) periodically rewrite the tuned values below
 * from their own profiles, silently undoing the kernel tuning.
 * Writes from those writers are ignored (reporting success so they
 * do not error-loop); any other writer -- the user through a kernel
 * manager, a root shell or Termux -- may still change the values
 * intentionally. comm is truncated to 15 chars, hence the prefixes.
 */
static inline bool tuning_lock_daemon(void)
{
	static const char * const daemons[] = {
		"mi_thermald",
		"thermald",
		"thermal-engin",	/* thermal-engine */
		"android.hardwar",	/* power/thermal HAL services */
		"vendor.qti",		/* vendor perf/power services */
		"perfd",
		"mpdecision",
		"powerhal",
		"init",
	};
	int i;

	for (i = 0; i < ARRAY_SIZE(daemons); i++)
		if (!strncmp(current->comm, daemons[i],
			     strlen(daemons[i])))
			return true;
	return false;
}

#endif /* _LINUX_TUNING_LOCK_H */
