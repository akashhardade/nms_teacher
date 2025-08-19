import 'package:cached_network_image/cached_network_image.dart';
import 'package:eschool_saas_staff/cubits/chat/groupChat.dart';
import 'package:eschool_saas_staff/ui/screens/groupChat/group_chat_screen.dart';
import 'package:eschool_saas_staff/ui/widgets/customCircularProgressIndicator.dart';
import 'package:eschool_saas_staff/ui/widgets/errorContainer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GroupListScreen extends StatefulWidget {
  const GroupListScreen({super.key});

  @override
  State<GroupListScreen> createState() => _GroupListScreenState();
}

class _GroupListScreenState extends State<GroupListScreen> {
  @override
  void initState() {
    super.initState();
    _fetchGroups();
  }

  void _fetchGroups() {
    context.read<GroupListCubit>().fetchGroups();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Chats'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchGroups,
          ),
        ],
      ),
      body: BlocBuilder<GroupListCubit, GroupListState>(
        bloc: context.read<GroupListCubit>(),
        builder: (context, state) {
          if (kDebugMode) {
            print("this is inside of group list $state");
          }
          if (state is GroupListLoading) {
            return const Center(child: CustomCircularProgressIndicator());
          }

          if (state is GroupListError) {
            return ErrorContainer(
              onTapRetry: _fetchGroups,
              errorMessage: state.message,
            );
          }

          if (state is GroupListLoaded) {
            // print(state.groups);
            if (state.groups.isEmpty) {
              return const Center(
                child: Text('No groups available'),
              );
            }

            return ListView.builder(
              itemCount: state.groups.length,
              itemBuilder: (context, index) {
                final group = state.groups[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        group['image'] != null ? CachedNetworkImageProvider(group['image']) : null,
                    child: group['image'] == null ? const Icon(Icons.group) : null,
                  ),
                  title: Text(group['name'] ?? ''),
                  subtitle: Text('${group['member_count'] ?? 0} members'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GroupChatConversationScreen(
                          groupId: group['id']!.toString(),
                          groupName: group['name'] ?? "",
                        ),
                      ),
                    );
                  },
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
      //   floatingActionButton: FloatingActionButton(
      //     onPressed: () {
      //       // TODO: Implement create group functionality
      //     },
      //     child: const Icon(Icons.add),
      //   ),
    );
  }
}
