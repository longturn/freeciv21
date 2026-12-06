// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#pragma once

#ifndef FC__MODPACK_DOWNLOAD_H
#define FC__MODPACK_DOWNLOAD_H

// utility
#include "netfile.h"

// tools
#include "modinst.h"

// std
#include <functional>

#define MODPACKDL_SUFFIX ".json"

#define MODPACK_CAPSTR "+modpack-1.0"
#define MODLIST_CAPSTR "+modpack-index-1.0"

#define FCMP_CONTROLD ".control"

using dl_msg_callback = nf_errmsg;
using dl_pb_callback = std::function<void(int downloaded, int max)>;

const char *download_modpack(const QUrl &url, const struct fcmp_params *fcmp,
                             const dl_msg_callback &mcb,
                             const dl_pb_callback &pbcb, int recursion = 0);

using modpack_list_setup_cb = std::function<void(
    const QString &name, const QUrl &url, const QString &version,
    const QString &license, enum modpack_type type, const QString &subtype,
    const QString &notes)>;

const char *download_modpack_list(const struct fcmp_params *fcmp,
                                  const modpack_list_setup_cb &cb,
                                  const dl_msg_callback &mcb);

#endif // FC__MODPACK_DOWNLOAD_H
