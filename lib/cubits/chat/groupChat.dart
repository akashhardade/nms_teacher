

import 'package:eschool_saas_staff/data/repositories/groupchatRepository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';


/// Base abstract class for all group chat states
abstract class GroupChatState {}

/// Initial state when the group messages haven't been loaded yet
class GroupMessagesInitial extends GroupChatState {}

/// State indicating that messages are currently being loaded
class GroupMessagesLoading extends GroupChatState {}

/// State representing an error occurred during group chat operations
class GroupMessagesError extends GroupChatState {
  final String message;

  GroupMessagesError(this.message);

  /// Getter to access the error message
  String get error => message;
}

/// State representing successfully loaded group messages
class GroupMessagesLoaded extends GroupChatState {
  final List<Map<String, dynamic>> messages;
  final Map<String, dynamic> timing;

  GroupMessagesLoaded({required this.messages, required this.timing});
}

/// Base abstract class for group list states
abstract class GroupListState {}

/// Initial state when the group list hasn't been loaded
class GroupListInitial extends GroupListState {}

/// State indicating that group list is being loaded
class GroupListLoading extends GroupListState {}

/// State representing successfully loaded group list
class GroupListLoaded extends GroupListState {
  final List<Map<String,dynamic>> groups;
  GroupListLoaded(this.groups);
}

/// State representing an error in group list operations
class GroupListError extends GroupListState {
  final String error;
  GroupListError(this.error);

  /// Getter to access the error message
  String get message => error;
}


///cubits

/// Cubit for managing group chat messages and operations

class GroupChatCubit extends Cubit<GroupChatState> {
  final GroupChatRepository repository;
  var timing = <String, dynamic>{};
  List<Map<String, dynamic>> messages = [];

  GroupChatCubit({required this.repository}) : super(GroupMessagesInitial());

  int _currentPage = 1;
  bool _isFetching = false;
  bool _hasMore = true;

  Future<void> fetchMessages({
    required int groupId,
    required int page,
    bool append = false,
  }) async {
    if (_isFetching || (!_hasMore && append)) return;
    _isFetching = true;
    try {
      final response = await repository.getGroupMessages(
        groupId: groupId,
        page: page,
      );
      final newMessages = List<Map<String, dynamic>>.from(response['data'] ??[]);
      if (append) {
        messages.addAll(newMessages);
      } else {
        messages = newMessages;
      }
      _hasMore = newMessages.isNotEmpty;
      _currentPage = page;
      emit(GroupMessagesLoaded(messages: messages, timing: timing));
    } catch (e) {
      emit(GroupMessagesError(e.toString()));
    }
    _isFetching = false;
  }



  Future<void> sendMessage({
    required int groupId,
    required String message,
    List<XFile>? files,
  }) async {
    try {
      await repository.sendGroupMessage(
        groupId: groupId,
        message: message,
        files: files,
      );
      await fetchMessages(groupId: groupId, page: 1);
    } catch (e) {
      print("Chat error: $e");
      // emit(GroupMessagesError(e.toString()));
    }
  }

  Future<void> loadMoreMessages({required int groupId}) async {
    if (_hasMore && !_isFetching) {
      await fetchMessages(groupId: groupId, page: _currentPage + 1, append: true);
    }
  }
}

class GroupListCubit extends Cubit<GroupListState> {
  final GroupChatRepository repository;
  GroupListCubit(this.repository) : super(GroupListInitial());
  List<Map<String, dynamic>> groups = [];

  void fetchGroups() async {
    emit(GroupListLoading());
    try {
      groups = await repository.getGroups();
      emit(GroupListLoaded(groups));
    } catch (e) {
      emit(GroupListError(e.toString()));
    }
  }
}