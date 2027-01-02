// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#include "connection.h"
#include "game.h"
#include "packets.h"
#include "report.h"
#include "ruleset.h"

#include <QBuffer>
#include <QScopeGuard>
#include <QTest>

#include <memory>

class test_server_report : public QObject {
  Q_OBJECT

private slots:
  void body_data();
  void body();
};

void test_server_report::body_data()
{
  QTest::addColumn<QByteArray>("text");
  QTest::addColumn<int>("part_count");
  QTest::addColumn<bool>("ruleset_description");

  constexpr int part_size = MAX_LEN_CONTENT - 1;
  const QByteArray short_text("Report text\n");
  const auto full_part = QByteArray(part_size - 1, 'a') + '\n';
  // Split a UTF-8 character across the packet boundary.
  const auto utf8 = QByteArray(part_size - 1, 'a') + "\xc3\xa4 city\n";

  QTest::newRow("short report") << short_text << 1 << false;
  QTest::newRow("full part") << full_part << 1 << false;
  QTest::newRow("multipart UTF-8") << utf8 << 2 << false;

  QTest::newRow("short ruleset description") << short_text << 1 << true;
  QTest::newRow("full ruleset description part") << full_part << 1 << true;
  QTest::newRow("multipart UTF-8 ruleset description") << utf8 << 2 << true;
  QTest::newRow("ruleset description with nearly full tail")
      << (QByteArray(part_size, 'a') + full_part.chopped(2) + '\n') << 2
      << true;
}

void test_server_report::body()
{
  QFETCH(QByteArray, text);
  QFETCH(int, part_count);
  QFETCH(bool, ruleset_description);

  QBuffer wire;
  QVERIFY(wire.open(QIODevice::ReadWrite));

  connection sender{}, receiver{};
  connection_common_init(&sender);
  connection_common_init(&receiver);
  const auto close_connections = qScopeGuard([&] {
    sender.sock = nullptr; // The test owns the buffer.
    connection_common_close(&sender);
    connection_common_close(&receiver);
  });
  sender.sock = &wire;
  conn_set_capability(&sender, "");
  conn_set_capability(&receiver, "");
  packet_server_join_reply joined{};
  joined.you_can_join = true;
  post_send_packet_server_join_reply(&sender, &joined);
  post_receive_packet_server_join_reply(&receiver, &joined);

  const std::unique_ptr<conn_list, decltype(&conn_list_destroy)> recipients(
      conn_list_new(), conn_list_destroy);
  conn_list_append(recipients.get(), &sender);
  if (ruleset_description) {
    auto *previous_description = game.ruleset_description;
    const auto previous_length = game.control.desc_length;
    const auto restore_description = qScopeGuard([&] {
      game.ruleset_description = previous_description;
      game.control.desc_length = previous_length;
    });
    game.ruleset_description = text.data();
    game.control.desc_length = text.size();
    send_ruleset_control(recipients.get());
  } else {
    page_conn(recipients.get(), "Caption", "Headline", text.constData());
  }

  QVERIFY(wire.seek(0));
  QCOMPARE(read_socket_data(&wire, receiver.buffer), wire.size());

  packet_type type = PACKET_LAST;
  void *packet = get_packet_from_connection(&receiver, &type);
  QVERIFY(packet);
  if (ruleset_description) {
    QCOMPARE(type, PACKET_RULESET_CONTROL);
    const std::unique_ptr<packet_ruleset_control> header(
        static_cast<packet_ruleset_control *>(packet));
    QCOMPARE(header->desc_length, text.size());
  } else {
    QCOMPARE(type, PACKET_PAGE_MSG);
    const std::unique_ptr<packet_page_msg> header(
        static_cast<packet_page_msg *>(packet));
    QCOMPARE(header->len, text.size());
    QCOMPARE(header->parts, part_count);
  }

  QByteArray body;
  for (int i = 0; i < part_count; ++i) {
    packet = get_packet_from_connection(&receiver, &type);
    QVERIFY(packet);
    if (ruleset_description) {
      QCOMPARE(type, PACKET_RULESET_DESCRIPTION_PART);
      const std::unique_ptr<packet_ruleset_description_part> part(
          static_cast<packet_ruleset_description_part *>(packet));
      body.append(part->text);
    } else {
      QCOMPARE(type, PACKET_PAGE_MSG_PART);
      const std::unique_ptr<packet_page_msg_part> part(
          static_cast<packet_page_msg_part *>(packet));
      body.append(part->lines);
    }
  }

  QCOMPARE(receiver.buffer->ndata, 0UL);
  QCOMPARE(body, text);
}

QTEST_GUILESS_MAIN(test_server_report)
#include "report.moc"
