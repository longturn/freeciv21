// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

// self
#include "modinst.h"

// generated
#include <fc_config.h>

// utility
#include "log.h"
#include "rand.h"
#include "shared.h"
#include "support.h"

// common
#include "fc_interface.h"

// tools
#include "download.h"
#include "mpdb.h"

// Qt
#include <QFileInfo>

// std
#include <ctime>

static char main_ii_filename[500];
static char scenario_ii_filename[500];

/**
   Load all required install info lists.
 */
void load_install_info_lists(struct fcmp_params *fcmp)
{
  char main_db_filename[500];
  char scenario_db_filename[500];

  fc_snprintf(main_db_filename, sizeof(main_db_filename),
              "%s/" DATASUBDIR "/" FCMP_CONTROLD "/mp.db",
              qUtf8Printable(fcmp->inst_prefix));
  fc_snprintf(scenario_db_filename, sizeof(scenario_db_filename),
              "%s/scenarios/" FCMP_CONTROLD "/mp.db",
              qUtf8Printable(fcmp->inst_prefix));

  fc_snprintf(main_ii_filename, sizeof(main_ii_filename),
              "%s/" DATASUBDIR "/" FCMP_CONTROLD "/modpacks.db",
              qUtf8Printable(fcmp->inst_prefix));
  fc_snprintf(scenario_ii_filename, sizeof(scenario_ii_filename),
              "%s/scenarios/" FCMP_CONTROLD "/modpacks.db",
              qUtf8Printable(fcmp->inst_prefix));

  if (QFileInfo::exists(main_db_filename)) {
    create_mpdb(main_db_filename, false);
    load_install_info_list(main_ii_filename);
  } else {
    open_mpdb(main_db_filename, false);
  }

  if (QFileInfo::exists(scenario_db_filename)) {
    create_mpdb(scenario_db_filename, true);
    load_install_info_list(scenario_ii_filename);
  } else {
    open_mpdb(scenario_db_filename, true);
  }
}

/**
   Initialize modpack installer
 */
void fcmp_init()
{
  init_nls();
  fc_srand(time(nullptr)); /* Needed at least for Windows version of
                              netfile_get_section_file() */
}

/**
   Deinitialize modpack installer
 */
void fcmp_deinit()
{
  /* log_init() was not done by fcmp_init(); we assume the caller called
   * fcmp_parse_cmdline() (which sets up logging) in between */
  log_close();
  free_libfreeciv();
  free_nls();
}
