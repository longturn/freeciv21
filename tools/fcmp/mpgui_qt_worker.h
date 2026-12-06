// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#pragma once

#ifndef FC__MPGUI_QT_WORKER_H
#define FC__MPGUI_QT_WORKER_H

#include <fc_config.h>

// tools
#include "download.h"

// Qt
#include <QString>
#include <QThread>
#include <QUrl>

class mpgui;
struct fcmp_params;

class mpqt_worker : public QThread {
  Q_OBJECT

public:
  mpqt_worker() : m_gui(nullptr), m_fcmp(nullptr){};
  void run() override;
  void download(const QUrl &url, mpgui *gui, fcmp_params *fcmp,
                const dl_msg_callback &msg_callback,
                const dl_pb_callback &pb_callback);

private:
  QUrl m_url;
  mpgui *m_gui;
  fcmp_params *m_fcmp;
  dl_msg_callback m_msg_callback;
  dl_pb_callback m_pb_callback;
};

#endif // FC__MPGUI_QT_WORKER_H
