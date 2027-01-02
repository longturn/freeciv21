// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: Freeciv21 and Freeciv Contributors

#include "connection.h"
#include "packets.h"
#include "report.h"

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

  constexpr int part_size = MAX_LEN_CONTENT - 1;
  QTest::newRow("short report") << QByteArray("Report text\n") << 1;
  QTest::newRow("full part") << (QByteArray(part_size - 1, 'a') + '\n')
                             << 1;
  // Split a UTF-8 character across the packet boundary.
  QTest::newRow("multipart UTF-8")
      << (QByteArray(part_size - 1, 'a') + "\xc3\xa4 city\n") << 2;
}

void test_server_report::body()
{
  QFETCH(QByteArray, text);
  QFETCH(int, part_count);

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
  page_conn(recipients.get(), "Caption", "Headline", text.constData());

  QVERIFY(wire.seek(0));
  QCOMPARE(read_socket_data(&wire, receiver.buffer), wire.size());

  packet_type type = PACKET_LAST;
  void *packet = get_packet_from_connection(&receiver, &type);
  QVERIFY(packet);
  QCOMPARE(type, PACKET_PAGE_MSG);
  const std::unique_ptr<packet_page_msg> header(
      static_cast<packet_page_msg *>(packet));
  QCOMPARE(header->len, text.size());
  QCOMPARE(header->parts, part_count);

  QByteArray body;
  for (int i = 0; i < part_count; ++i) {
    packet = get_packet_from_connection(&receiver, &type);
    QVERIFY(packet);
    QCOMPARE(type, PACKET_PAGE_MSG_PART);
    const std::unique_ptr<packet_page_msg_part> part(
        static_cast<packet_page_msg_part *>(packet));
    body.append(part->lines);
  }

  QCOMPARE(receiver.buffer->ndata, 0UL);
  QCOMPARE(body, text);
}

QTEST_GUILESS_MAIN(test_server_report)
#include "report.moc"
