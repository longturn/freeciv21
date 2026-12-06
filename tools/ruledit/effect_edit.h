// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#pragma once

#ifndef FC__EFFECT_EDIT_H
#define FC__EFFECT_EDIT_H

// common
#include "fc_types.h"
#include "requirements.h"

// Qt
#include <QAction>
#include <QCloseEvent>
#include <QDialog>
#include <QListWidget>
#include <QToolButton>

class QSpinBox;

class ruledit_gui;

enum effect_filter_main_class {
  EFMC_NORMAL,
  EFMC_NONE, // No requirements
  EFMC_ALL   // Any requirements
};

struct effect_list_fill_data {
  struct universal *filter;
  enum effect_filter_main_class efmc;
  class effect_edit *edit;
  int num;
};

class effect_edit : public QDialog {
  Q_OBJECT

public:
  explicit effect_edit(ruledit_gui *ui_in, const QString &target,
                       struct universal *filter_in,
                       enum effect_filter_main_class efmc_in);
  ~effect_edit() override;
  void refresh();
  void add(const char *msg);
  void add_effect_to_list(struct effect *peffect,
                          struct effect_list_fill_data *data);

  struct universal *filter_get();

  enum effect_filter_main_class efmc;

private:
  ruledit_gui *ui;

  QString name;
  QListWidget *list_widget;
  struct universal filter;
  struct effect_list *effects;

  struct effect *selected;
  int selected_nbr = -1;

  QToolButton *edit_type_button;
  QSpinBox *value_box;

private slots:
  void select_effect();
  void fill_active();
  void edit_reqs();
  void close_now();

  void effect_type_menu(QAction *action);
  void set_value(int value);

protected:
  void closeEvent(QCloseEvent *event) override;
};

#endif // FC__EFFECT_EDIT_H
