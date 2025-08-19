import 'dart:developer';
import 'dart:io';

import 'package:eschool_saas_staff/cubits/authentication/authCubit.dart';
import 'package:eschool_saas_staff/cubits/chat/groupChat.dart';
import 'package:eschool_saas_staff/ui/screens/home/widgets/chatContainer/widgets/selectAttachementBottomsheet.dart';
import 'package:eschool_saas_staff/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class GroupChatConversationScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const GroupChatConversationScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<GroupChatConversationScreen> createState() => _GroupChatConversationScreenState();
}

class _GroupChatConversationScreenState extends State<GroupChatConversationScreen> {
  final TextEditingController _messageController = TextEditingController();
  List<XFile> selectedAttachments = [];
  var timing;
  // Assuming userdata is a variable that holds user details
  var userdata;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // BlocProvider.of<GroupChatCubit>(context).getChatTiming();
    bool isTeacher = context.read<AuthCubit>().isTeacher();
    if (isTeacher) {
      userdata = BlocProvider.of<AuthCubit>(context).getUserDetails();
    }
    // else{
    //   userdata = BlocProvider.of<AuthCubit>(context).getStudentDetails();
    // }
    context.read<GroupChatCubit>().fetchMessages(groupId: int.parse(widget.groupId), page: 1);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100) {
      // User scrolled to the top (since ListView is reversed)
      context.read<GroupChatCubit>().loadMoreMessages(groupId: int.parse(widget.groupId));
    }
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildDateHeader(DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Text(
        Utils.getTranslatedLabel(date.relativeFormatedDate),
        style: TextStyle(
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.groupName, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              children: [
                Expanded(
                  child: BlocBuilder<GroupChatCubit, GroupChatState>(
                    builder: (context, state) {
                      log(state.toString());
                      if (state is GroupMessagesLoading) {
                        return const Center(child: CircularProgressIndicator());
                      } else if (state is GroupMessagesLoaded) {
                        // print("this is the group messages loaded state ${state.messages}");
                        final messages = state.messages;
                        if (messages.isEmpty) {
                          return const Center(child: Text('No messages yet.'));
                        }
                        bool showDateHeader(int idx) {
                          if (idx == messages.length - 1) return true;

                          final currDate = messages[idx]['created_at'];
                          final nextDate = messages[idx + 1]['created_at'];

                          return !isSameDay(DateTime.parse(currDate), DateTime.parse(nextDate));
                        }

                        return LayoutBuilder(
                          builder: (context, constraints) {
                            return ListView.builder(
                              controller: _scrollController,
                              reverse: true,
                              itemCount: messages.length,
                              itemBuilder: (context, index) {
                                final msg = messages[index];
                                final isMe = msg['sender']['id'] == userdata.id;
                                return Column(
                                  crossAxisAlignment:
                                      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                  children: [
                                    if (showDateHeader(index))
                                      Align(
                                        alignment: Alignment.center,
                                        child: _buildDateHeader(DateTime.parse(msg['created_at'])),
                                      ),
                                    if (msg['message'] != null)
                                      _buildMessageWidget(
                                        constraints: constraints,
                                        msg: msg,
                                        isMe: isMe,
                                      ),
                                  ],
                                );
                              },
                            );
                          },
                        );
                      }
                      //  else if (state is GroupMessagesError) {
                      //   return Center(child: Text(state.error));
                      // }
                      else {
                        return const SizedBox.shrink();
                      }
                    },
                  ),
                ),
                if (selectedAttachments.isNotEmpty)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: Theme.of(context).colorScheme.surface,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: selectedAttachments
                              .map(
                                (e) => Container(
                                  width: 120,
                                  height: 100,
                                  margin: const EdgeInsetsDirectional.only(
                                    start: 10,
                                    end: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      e.path.endsWith('.jpg') ||
                                              e.path.endsWith('.jpeg') ||
                                              e.path.endsWith('.png')
                                          ? ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: Image.file(
                                                File(e.path),
                                                fit: BoxFit.fitWidth,
                                              ),
                                            )
                                          : Column(
                                              mainAxisSize: MainAxisSize.min,
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.insert_drive_file_outlined,
                                                  size: 24,
                                                  color: Theme.of(context).colorScheme.surface,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  e.name,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Theme.of(context).colorScheme.surface,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),

                                      ///
                                      Align(
                                        alignment: AlignmentDirectional.topEnd,
                                        child: InkWell(
                                          onTap: () {
                                            setState(() {
                                              selectedAttachments.remove(e);
                                            });
                                          },
                                          child: Container(
                                            height: 24,
                                            width: 24,
                                            margin: const EdgeInsetsDirectional.only(
                                              end: 8,
                                              top: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.white,
                                              border: Border.all(
                                                color: Colors.red,
                                                width: 1,
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            child: const Icon(
                                              Icons.close_rounded,
                                              color: Colors.red,
                                              size: 15,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                _buildSendMessageContainer(),
              ],
            ),
          ),
        ));
  }

  Widget _buildSendMessageContainer() {
    void onTapSendMessage() {
      // If timing is null or empty, allow sending message
      // Get timing value from cubit
      timing = context.read<GroupChatCubit>().state is GroupMessagesLoaded
          ? (context.read<GroupChatCubit>().state as GroupMessagesLoaded).timing
          : {};

      if (timing == null || (timing is Map && timing.isEmpty)) {
        // continue to send
      } else {
        // Parse group timing
        final groupStart = DateTime.tryParse(timing['group_start_at'] ?? '');
        final groupEnd = DateTime.tryParse(timing['group_end_at'] ?? '');
        final now = DateTime.now();

        if (groupStart != null && groupEnd != null) {
          if (now.isBefore(groupStart) || now.isAfter(groupEnd)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('You can only send messages during the group chat time.')),
            );
            return;
          }
        }
      }
      if (_messageController.text.isEmpty && selectedAttachments.isEmpty) {
        return;
      }

      context.read<GroupChatCubit>().sendMessage(
            groupId: int.parse(widget.groupId),
            message: _messageController.text,
            files: selectedAttachments, // Use the correct parameter name
          );
      _messageController.clear();
      setState(() {
        selectedAttachments = [];
      });
    }

    return Container(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 100),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(50),
            color: Theme.of(context).scaffoldBackgroundColor,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  Utils.showBottomSheet(
                    child: SelectAttachmentBottomSheet(
                      updateAttachments: (attachments) {
                        setState(() {
                          selectedAttachments = attachments;
                        });
                      },
                    ),
                    context: context,
                  );
                },
                child: CircleAvatar(
                  radius: 15.5,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Transform.rotate(
                      angle: -3.14 / 2,
                      child: Icon(
                        Icons.attachment,
                        size: 20.0,
                        color: Theme.of(context).scaffoldBackgroundColor,
                      )),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  maxLines: null,
                  controller: _messageController,
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.zero,
                    hintText: Utils.getTranslatedLabel("typeMessageHere"),
                    border: InputBorder.none,
                    hintStyle: TextStyle(
                      fontSize: 14.0,
                      color: Theme.of(context).colorScheme.secondary.withOpacity(0.75),
                    ),
                  ),
                ),
              ),
              InkWell(
                onTap: onTapSendMessage,
                child: CircleAvatar(
                  radius: 15.5,
                  backgroundColor: Colors.transparent,
                  child: Icon(
                    Icons.send,
                    color: Theme.of(context).colorScheme.secondary.withOpacity(0.75),
                  ),
                ),
              )
            ],
          ),
        ));
  }

  Widget _buildMessageContainer({
    required BoxConstraints boxConstraints,
    required Map<String, dynamic> message,
    required bool isMe,
  }) {
    const double radius = 10;
    final isRTL = Directionality.of(context).name == TextDirection.rtl.name;
    bool flipAngleX = isRTL ? !isMe : isMe;
    final colorScheme = Theme.of(context).colorScheme;

    // Attachments: expects a List<Map<String, dynamic>> or List<dynamic>
    final attachments = message['attachments'] ?? [];

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Align(
        alignment: isMe ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.flip(
                  flipX: flipAngleX,
                  child: CustomPaint(
                    painter: MessageContainerPainter(
                      radius: radius,
                      color: isMe ? colorScheme.surface : colorScheme.primary,
                    ),
                    child: Container(
                      padding: EdgeInsetsDirectional.only(
                        start: isRTL ? 10 : 20,
                        end: isRTL ? 20 : 10,
                        bottom: 5,
                        top: 5,
                      ),
                      constraints: BoxConstraints(
                        maxWidth: boxConstraints.maxWidth * (0.75),
                      ),
                      child: Transform.flip(
                        flipX: flipAngleX,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (attachments.isNotEmpty)
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ...attachments.map<Widget>(
                                    (e) {
                                      final fileType = e['fileType'] ?? '';
                                      final fileUrl = e['file'] ?? '';
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 10),
                                        child: (fileType == 'jpg' ||
                                                fileType == 'jpeg' ||
                                                fileType == 'png')
                                            ? Stack(
                                                children: [
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(8),
                                                    child: Image.network(
                                                      fileUrl,
                                                      width: 256,
                                                      height: 256,
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                  PositionedDirectional(
                                                    top: 15,
                                                    end: 15,
                                                    child: InkWell(
                                                      onTap: () async {
                                                        // Implement your download logic here
                                                      },
                                                      child: Icon(
                                                        Icons.download_rounded,
                                                        size: 24,
                                                        color: isMe
                                                            ? colorScheme.secondary
                                                            : Theme.of(context)
                                                                .scaffoldBackgroundColor,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              )
                                            : Row(
                                                children: [
                                                  Icon(
                                                    Icons.insert_drive_file_outlined,
                                                    size: 24,
                                                    color: isMe
                                                        ? colorScheme.secondary
                                                        : Theme.of(context).scaffoldBackgroundColor,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      fileUrl.split('/').last,
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        color: isMe
                                                            ? colorScheme.secondary
                                                            : Theme.of(context)
                                                                .scaffoldBackgroundColor,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  InkWell(
                                                    onTap: () async {
                                                      // Implement your download logic here
                                                    },
                                                    child: Icon(
                                                      Icons.download_rounded,
                                                      size: 24,
                                                      color: isMe
                                                          ? colorScheme.secondary
                                                          : Theme.of(context)
                                                              .scaffoldBackgroundColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      );
                                    },
                                  ).toList(),
                                ],
                              ),
                            if (message['message'] != null)
                              if (!isMe)
                                Text(
                                  _formatSenderName(message['sender']),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.0,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            Text(
                              message['message'] ?? "",
                              style: TextStyle(
                                color: isMe
                                    ? colorScheme.secondary
                                    : Theme.of(context).scaffoldBackgroundColor,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Utils.hourMinutesDateFormat.format(
                    DateTime.tryParse(message['created_at'] ?? '') ?? DateTime.now(),
                  ),
                  style: TextStyle(
                    fontSize: 12.0,
                    color: colorScheme.secondary.withOpacity(0.75),
                  ),
                ),
                const SizedBox(width: 15),
                // Icon(
                //   message['read_at'] != null
                //       ? Icons.done_all_rounded
                //       : Icons.done_rounded,
                //   size: 15,
                // ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageWidget({
    required BoxConstraints constraints,
    required Map<String, dynamic> msg,
    required bool isMe,
  }) {
    return _buildMessageContainer(
      boxConstraints: constraints,
      message: msg,
      isMe: isMe,
    );
  }

  String _formatSenderName(Map<String, dynamic> sender) {
    // Adjust this logic based on your sender object structure
    String formatCamelCase(String name) {
      if (name.isEmpty) return name;
      return name
          .split(' ')
          .map((word) =>
              word.isNotEmpty ? '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}' : '')
          .join(' ');
    }

    if (sender case {'name': String name}) {
      return formatCamelCase(name);
    } else if (sender case {'first_name': String first, 'last_name': String last}) {
      return formatCamelCase('$first $last');
    } else if (sender case {'first_name': String first}) {
      return formatCamelCase(first);
    }
    return '';
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}

class MessageContainerPainter extends CustomPainter {
  final double radius;
  final Color color;

  MessageContainerPainter({this.radius = 10, required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.fill;

    Path path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width - radius, 0);

    ///[First top end curve]
    path.quadraticBezierTo(size.width, 0, size.width, radius);
    path.lineTo(size.width, size.height - radius);

    ///[Second bottom end curve]
    path.quadraticBezierTo(size.width, size.height, size.width - radius, size.height);

    path.lineTo(radius * 2, size.height);

    ///[Third bottom start curve]
    path.quadraticBezierTo(radius, size.height, radius, size.height - radius);

    path.lineTo(radius, radius);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return true;
  }
}
