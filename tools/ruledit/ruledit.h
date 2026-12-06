// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#pragma once

#ifndef FC__RULEDIT_H
#define FC__RULEDIT_H

// Qt
#include <QString>
#include <QWidget>

void show_experimental(QWidget *wdg);

struct ruledit_arguments {
  // Ruleset name. Is empty if not specified.
  QString ruleset;
};

extern struct ruledit_arguments reargs;

#endif // FC__RULEDIT_H
