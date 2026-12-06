// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

// self
#include "mpgui_qt_worker.h"

// utility
#include "fcintl.h"

// tools
#include "download.h"
#include "mpgui_qt.h"

// Qt
#include <QApplication>
#include <QHeaderView>
#include <QLabel>
#include <QUrl>

/**
   Run download thread
 */
void mpqt_worker::run()
{
  auto errmsg =
      download_modpack(m_url, m_fcmp, m_msg_callback, m_pb_callback);

  if (errmsg != nullptr) {
    m_msg_callback(errmsg);
  } else {
    m_msg_callback(_("Ready"));
  }

  m_gui->refresh_list_versions_thr();
}

/**
   Start thread to download and install given modpack.
 */
void mpqt_worker::download(const QUrl &url, class mpgui *gui,
                           struct fcmp_params *fcmp,
                           const dl_msg_callback &msg_callback,
                           const dl_pb_callback &pb_callback)
{
  m_url = url;
  m_gui = gui;
  m_fcmp = fcmp;
  m_msg_callback = msg_callback;
  m_pb_callback = pb_callback;

  start();
}
