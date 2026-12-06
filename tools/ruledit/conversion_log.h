// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#pragma once

#ifndef FC__CONVERSION_LOG_H
#define FC__CONVERSION_LOG_H

// Qt
#include <QDialog>
#include <QTextEdit>

class conversion_log : public QDialog {
  Q_OBJECT

public:
  explicit conversion_log();
  void add(const char *msg);

private:
  QTextEdit *area;

private slots:
  void close_now();
};

#endif // FC__CONVERSION_LOG_H
