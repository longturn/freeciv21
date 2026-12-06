// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#pragma once

#ifndef FC__MPDB_H
#define FC__MPDB_H

// common
#include "fc_types.h"

// tools
#include "download.h" // IWYU pragma: keep -- compile fails without

struct install_info {
  char name[MAX_LEN_NAME];
  enum modpack_type type;
  char version[MAX_LEN_NAME];
};

#define SPECLIST_TAG install_info
#define SPECLIST_TYPE struct install_info
#include "speclist.h"

#define install_info_list_iterate(ii_list, item)                            \
  TYPED_LIST_ITERATE(struct install_info, ii_list, item)
#define install_info_list_iterate_end LIST_ITERATE_END

// Backward compatibility to pre-sqlite database versions
void load_install_info_list(const char *filename);

void create_mpdb(const char *filename, bool scenario_db);
void open_mpdb(const char *filename, bool scenario_db);
void close_mpdbs();

bool mpdb_update_modpack(const char *name, enum modpack_type type,
                         const char *version);
const char *mpdb_installed_version(const char *name, enum modpack_type type);

#endif // FC__MPDB_H
