// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#pragma once

#ifndef FC__MPGUI_QT_H
#define FC__MPGUI_QT_H

// generated
#include <fc_config.h>

// tools
#include "modinst.h"

// Qt
#include <QApplication>
#include <QCloseEvent>
#include <QMainWindow>
#include <QModelIndex>
#include <QUrl>

class QLabel;
class QLineEdit;
class QProgressBar;
class QTableWidget;

class mpgui_main : public QMainWindow {
  Q_OBJECT

public:
  mpgui_main(QApplication *qapp_in, QWidget *central_in);

private:
  void popup_quit_dialog();
  QApplication *qapp;
  QWidget *central;

protected:
  void closeEvent(QCloseEvent *event) override;
};

class mpgui : public QObject {
  Q_OBJECT

public:
  void setup(QWidget *central, struct fcmp_params *fcmp);
  void display_msg_thr(const QString &msg);
  void progress_thr(int downloaded, int max);
  void setup_list(const QString &name, const QUrl &url,
                  const QString &version, const QString &license,
                  enum modpack_type type, const QString &subtype,
                  const QString &notes);
  void refresh_list_versions_thr();

signals:
  void display_msg_thr_signal(QString msg);
  void progress_thr_signal(int downloaded, int max);
  void refresh_list_versions_thr_signal();

public slots:
  void display_msg(const QString &msg);
  void progress(int downloaded, int max);
  void refresh_list_versions();

private slots:
  void URL_given();
  void row_selected(int, int);
  void row_download(const QModelIndex &);

private:
  QLineEdit *URLedit;
  QLabel *msg_dspl;
  QProgressBar *bar;
  QTableWidget *mplist_table;
};

#endif // FC__MPGUI_QT_H
