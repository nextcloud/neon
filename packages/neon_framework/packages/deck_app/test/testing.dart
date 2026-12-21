import 'dart:convert';

import 'package:http/http.dart';

Response ocs(Object? data) => Response(
      json.encode({
        'ocs': {
          'meta': {'status': 'ok', 'statuscode': 200},
          'data': data,
        },
      }),
      200,
      headers: {'content-type': 'application/json'},
    );

Map<String, dynamic> boardJson(int id, String title, {String color = '0082c9', bool archived = false}) => {
      'id': id,
      'title': title,
      'owner': 'admin',
      'teamId': null,
      'color': color,
      'archived': archived,
      'labels': <dynamic>[],
      'acl': <dynamic>[],
      'permissions': {
        'PERMISSION_READ': true,
        'PERMISSION_EDIT': true,
        'PERMISSION_MANAGE': true,
        'PERMISSION_SHARE': true,
      },
      'users': <dynamic>[],
      'stacks': <dynamic>[],
      'activeSessions': <dynamic>[],
      'deletedAt': 0,
      'lastModified': 0,
      'shareToken': null,
      'externalId': null,
      'settings': <dynamic>[],
      'ETag': '',
    };

Map<String, dynamic> cardJson(
  int id,
  int stackId,
  int order, {
  String? title,
  String description = '',
  String? done,
  String? duedate,
  List<Map<String, dynamic>> labels = const [],
  List<Map<String, dynamic>> assignedUsers = const [],
  int commentsCount = 0,
}) =>
    {
      'id': id,
      'title': title ?? 'Card $id',
      'description': description,
      'color': null,
      'stackId': stackId,
      'type': 'plain',
      'lastModified': 0,
      'lastEditor': null,
      'createdAt': 0,
      'labels': labels,
      'assignedUsers': assignedUsers,
      'attachments': <dynamic>[],
      'attachmentCount': 0,
      'owner': {'primaryKey': 'admin', 'uid': 'admin', 'displayname': 'admin', 'type': 0},
      'order': order,
      'archived': false,
      'done': done,
      'duedate': duedate,
      'startdate': null,
      'deletedAt': 0,
      'commentsUnread': 0,
      'commentsCount': commentsCount,
      'dependentCards': <dynamic>[],
      'ETag': '',
    };

Map<String, dynamic> stackJson(
  int id,
  int order,
  List<Map<String, dynamic>> cards, {
  String? title,
  bool isDoneColumn = false,
}) =>
    {
      'id': id,
      'title': title ?? 'Stack $id',
      'boardId': 1,
      'deletedAt': 0,
      'lastModified': 0,
      'cards': cards,
      'order': order,
      'isDoneColumn': isDoneColumn,
      'ETag': '',
    };

Map<String, dynamic> labelJson(int id, String title, String color) => {
      'id': id,
      'title': title,
      'color': color,
      'boardId': 1,
      'cardId': null,
      'lastModified': 0,
      'ETag': '',
    };

Map<String, dynamic> assignmentJson(int id, int cardId, Object participant) => {
      'id': id,
      'participant': participant,
      'cardId': cardId,
      'type': 0,
    };

Map<String, dynamic> participantJson(String uid, String displayname) => {
      'primaryKey': uid,
      'uid': uid,
      'displayname': displayname,
      'type': 0,
    };
