// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#pragma once

// Qt
#include <QDialog>
#include <QTextEdit>

class ruledit_gui;

class requirers_dlg : public QDialog {
  Q_OBJECT

public:
  explicit requirers_dlg(ruledit_gui *ui_in);
  void clear(const char *title);
  void add(const char *msg);

private:
  ruledit_gui *ui;

  QTextEdit *area;

private slots:
  void close_now();
};
