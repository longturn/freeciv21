// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#pragma once

#ifndef FC__EDIT_UTYPE_H
#define FC__EDIT_UTYPE_H

// Qt
#include <QAction>
#include <QDialog>

class QToolButton;

class ruledit_gui;

class edit_utype : public QDialog {
  Q_OBJECT

public:
  explicit edit_utype(ruledit_gui *ui_in, struct unit_type *utype_in);
  void refresh();

private:
  ruledit_gui *ui;
  struct unit_type *utype;
  QToolButton *req_button;

private slots:
  void req_menu(QAction *action);
};

#endif // FC__EDIT_UTYPE_H
