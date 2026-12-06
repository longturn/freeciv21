// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

// self
#include "edit_utype.h"

// utility
#include "fcintl.h"

// common
#include "tech.h"
#include "unittype.h"

// tools
#include "ruledit_qt.h"
#include "tab_tech.h"

// Qt
#include <QAction>
#include <QByteArray>
#include <QDialog>
#include <QGridLayout>
#include <QMenu>
#include <QToolButton>
#include <QVBoxLayout>

/**
   Setup edit_utype object
 */
edit_utype::edit_utype(ruledit_gui *ui_in, struct unit_type *utype_in)
    : QDialog()
{
  QVBoxLayout *main_layout = new QVBoxLayout(this);
  QGridLayout *unit_layout = new QGridLayout();
  QLabel *label;
  QMenu *req;

  ui = ui_in;
  utype = utype_in;

  setWindowTitle(QString::fromUtf8(utype_rule_name(utype)));

  label = new QLabel(QString::fromUtf8(R__("Requirement")));
  label->setParent(this);

  req = new QMenu();
  req_button = new QToolButton();
  req_button->setParent(this);
  req_button->setMenu(req);
  tab_tech::techs_to_menu(req);
  connect(req_button, &QToolButton::triggered, this, &edit_utype::req_menu);

  unit_layout->addWidget(label, 0, 0);
  unit_layout->addWidget(req_button, 0, 1);

  refresh();

  main_layout->addLayout(unit_layout);

  setLayout(main_layout);
}

/**
   Refresh the information.
 */
void edit_utype::refresh()
{
  req_button->setText(tab_tech::tech_name(utype->require_advance));
}

/**
   User selected tech to be req of utype
 */
void edit_utype::req_menu(QAction *action)
{
  struct advance *padv;
  QByteArray an_bytes;

  an_bytes = action->text().toUtf8();
  padv = advance_by_rule_name(an_bytes.data());

  if (padv != nullptr) {
    utype->require_advance = padv;

    refresh();
  }
}
