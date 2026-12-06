// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

// self
#include "conversion_log.h"

// utility
#include "fcintl.h"

// Qt
#include <QAbstractButton>
#include <QDialog>
#include <QGridLayout>
#include <QPushButton>
#include <QString>
#include <QTextEdit>

/**
   Setup conversion_log object
 */
conversion_log::conversion_log() : QDialog()
{
  QGridLayout *main_layout = new QGridLayout(this);
  QPushButton *close_button;
  int row = 0;

  area = new QTextEdit();
  area->setParent(this);
  area->setReadOnly(true);
  main_layout->addWidget(area, row++, 0);

  close_button = new QPushButton(QString::fromUtf8(R__("Close")), this);
  connect(close_button, &QAbstractButton::pressed, this,
          &conversion_log::close_now);
  main_layout->addWidget(close_button, row++, 0);

  setLayout(main_layout);
  setWindowTitle(QString::fromUtf8(R__("Old ruleset to a new format")));

  setVisible(false);
}

/**
   Add entry
 */
void conversion_log::add(const char *msg)
{
  area->append(QString::fromUtf8(msg));
  setVisible(true);
}

/**
   User pushed close button
 */
void conversion_log::close_now() { done(0); }
