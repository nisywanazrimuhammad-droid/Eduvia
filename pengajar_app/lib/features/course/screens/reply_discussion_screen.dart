import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/api_client.dart';
import 'discussion_solved_screen.dart';

class ReplyDiscussionScreen extends StatefulWidget {
  final String studentName;
  final String questionTitle;
  final int? discussionId;

  const ReplyDiscussionScreen({
    super.key,
    this.studentName = 'Rian',
    this.questionTitle = 'Elemen tidak mau ke tengah dengan flexbox',
    this.discussionId,
  });

  @override
  State<ReplyDiscussionScreen> createState() => _ReplyDiscussionScreenState();
}

class _ReplyDiscussionScreenState extends State<ReplyDiscussionScreen> {
  late final TextEditingController _replyController;
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    _replyController = TextEditingController(
      text:
          'Pastikan container pembungkusnya sudah diberi properti display: flex terlebih dahulu ya ${widget.studentName}!',
    );
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _sendOfficialReply() async {
    if (_isSending) return;
    final answer = _replyController.text.trim();
    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap tulis jawaban resmi sebelum mengirim.'),
          backgroundColor: AppColors.redAlert,
        ),
      );
      return;
    }

    if (AppState.instance.isAuthenticated && widget.discussionId != null) {
      setState(() => _isSending = true);
      try {
        await AppState.instance.solveDiscussionOnApi(
          widget.discussionId!,
          answer,
        );
      } on ApiException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: AppColors.redAlert),
          );
          setState(() => _isSending = false);
        }
        return;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal mengirim jawaban resmi: $e'),
              backgroundColor: AppColors.redAlert,
            ),
          );
          setState(() => _isSending = false);
        }
        return;
      }
      if (mounted) setState(() => _isSending = false);
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DiscussionSolvedScreen(
          studentName: widget.studentName,
          questionTitle: widget.questionTitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Beri Jawaban',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Label: Jawaban Penjelasan Anda
              const Text(
                'Jawaban Penjelasan Anda',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                ),
              ),
              const SizedBox(height: 8),

              // Textarea Input Jawaban
              TextFormField(
                controller: _replyController,
                maxLines: 6,
                minLines: 4,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textHeading,
                ),
                decoration: InputDecoration(
                  hintText: 'Tuliskan jawaban penjelasan Anda...',
                  hintStyle: const TextStyle(color: AppColors.authHint, fontSize: 14),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.buttonPurple, width: 1.5),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Tombol Kirim Jawaban Resmi
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSending ? null : _sendOfficialReply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Kirim Jawaban Resmi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.2,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

