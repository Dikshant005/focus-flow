// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_state.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SessionStateAdapter extends TypeAdapter<SessionState> {
  @override
  final int typeId = 3;

  @override
  SessionState read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return SessionState.idle;
      case 1:
        return SessionState.running;
      default:
        return SessionState.idle;
    }
  }

  @override
  void write(BinaryWriter writer, SessionState obj) {
    switch (obj) {
      case SessionState.idle:
        writer.writeByte(0);
        break;
      case SessionState.running:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
