import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserModel? user;

  const HomeScreen({super.key, this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _handleLogout() async {
    await AuthRepository.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final initials = user?.fullName
            .trim()
            .split(' ')
            .map((e) => e.isEmpty ? '' : e[0])
            .take(2)
            .join()
            .toUpperCase() ??
        'U';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ─────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF1E3C72),
            actions: [
              IconButton(
                tooltip: 'Đăng xuất',
                icon: const Icon(Icons.logout_rounded, color: Colors.white),
                onPressed: () => _confirmLogout(context),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                    child: Row(
                      children: [
                        // Avatar
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Colors.white.withOpacity(0.2),
                          child: Text(
                            initials,
                            style: GoogleFonts.inter(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Xin chào! 👋',
                                style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: Colors.white70),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user?.fullName ?? 'Manager',
                                style: GoogleFonts.inter(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Icons.verified_rounded,
                                      size: 14, color: Colors.greenAccent),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Đã xác thực',
                                    style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Colors.greenAccent),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Content ──────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Account info card
                _InfoCard(
                  title: 'Thông tin tài khoản',
                  icon: Icons.person_outline_rounded,
                  children: [
                    _InfoRow(
                        label: 'Họ tên',
                        value: user?.fullName ?? '—'),
                    const Divider(height: 20),
                    _InfoRow(
                        label: 'Email',
                        value: user?.email ?? '—'),
                    const Divider(height: 20),
                    _InfoRow(
                        label: 'Vai trò',
                        value: 'Quản trị viên'),
                  ],
                ),
                const SizedBox(height: 16),

                // Quick actions
                _InfoCard(
                  title: 'Chức năng',
                  icon: Icons.grid_view_rounded,
                  children: [
                    _ActionTile(
                      icon: Icons.dashboard_rounded,
                      color: const Color(0xFF1E3C72),
                      label: 'Dashboard',
                      subtitle: 'Tổng quan hệ thống',
                    ),
                    _ActionTile(
                      icon: Icons.people_alt_rounded,
                      color: const Color(0xFF2A7B9B),
                      label: 'Quản lý người dùng',
                      subtitle: 'Thêm, sửa, xoá tài khoản',
                    ),
                    _ActionTile(
                      icon: Icons.bar_chart_rounded,
                      color: const Color(0xFF27AE60),
                      label: 'Báo cáo & Thống kê',
                      subtitle: 'Phân tích dữ liệu',
                    ),
                    _ActionTile(
                      icon: Icons.settings_rounded,
                      color: Colors.grey[700]!,
                      label: 'Cài đặt hệ thống',
                      subtitle: 'Cấu hình ứng dụng',
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Version info
                Center(
                  child: Text(
                    'Manager App v1.0.0 • Auth by JWT + OTP',
                    style: GoogleFonts.inter(
                        fontSize: 12, color: Colors.grey[400]),
                  ),
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Đăng xuất',
            style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
        content: Text('Bạn có chắc muốn đăng xuất?',
            style: GoogleFonts.inter()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Huỷ',
                style: GoogleFonts.inter(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _handleLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3C72),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text('Đăng xuất', style: GoogleFonts.inter()),
          ),
        ],
      ),
    );
  }
}

// ── Helpers ──────────────────────────────────────────────────────────────────
class _InfoCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _InfoCard(
      {required this.title, required this.icon, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF1E3C72)),
              const SizedBox(width: 8),
              Text(title,
                  style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E3C72))),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.inter(color: Colors.grey[500], fontSize: 14)),
        Text(value,
            style: GoogleFonts.inter(
                fontWeight: FontWeight.w600, fontSize: 14)),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String subtitle;

  const _ActionTile(
      {required this.icon,
      required this.color,
      required this.label,
      required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600, fontSize: 14)),
                Text(subtitle,
                    style:
                        GoogleFonts.inter(color: Colors.grey[500], fontSize: 12)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              color: Colors.grey[400], size: 20),
        ],
      ),
    );
  }
}
