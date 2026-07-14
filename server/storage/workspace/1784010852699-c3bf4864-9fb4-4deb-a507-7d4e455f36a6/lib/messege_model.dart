class Message {
  final int? id;
  final int roomId;
  final int senderId;
  final String content;
  final String timestamp;
  final int status;

  Message({
    this.id,
    required this.roomId,
    required this.senderId,
    required this.content,
    required this.timestamp,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'roomId': roomId,
      'senderId': senderId,
      'content': content,
      'timestamp': timestamp,
      'status': status,
    };
  }

  static Message fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'],
      roomId: map['roomId'],
      senderId: map['senderId'],
      content: map['content'],
      timestamp: map['timestamp'],
      status: map['status'],
    );
  }
}
