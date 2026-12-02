import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';

const _background = Color(0xFFF1F2F7);
const _border = Color(0xFFE1E6F0);
const _green = Color(0xFF0F9B66);
const _greenBg = Color(0xFFE7FBF2);
const _amber = Color(0xFFD97706);
const _amberBg = Color(0xFFFFF1CF);
const _red = Color(0xFFDC4545);
const _redBg = Color(0xFFFFE6E6);
const _purple = Color(0xFF9747C7);
const _purpleBg = Color(0xFFF7E9FF);

enum _RequestStatus { diagnosing, waiting, progress, done, cancelled }

extension _RequestStatusView on _RequestStatus {
  String get label {
    switch (this) {
      case _RequestStatus.diagnosing: return 'جارِ التشخيص';
      case _RequestStatus.waiting: return 'بانتظار موافقتك';
      case _RequestStatus.progress: return 'قيد التنفيذ';
      case _RequestStatus.done: return 'تم الإنجاز';
      case _RequestStatus.cancelled: return 'ملغي';
    }
  }

  Color get color {
    switch (this) {
      case _RequestStatus.diagnosing: return _purple;
      case _RequestStatus.waiting: return _amber;
      case _RequestStatus.progress: return AppColors.navy;
      case _RequestStatus.done: return _green;
      case _RequestStatus.cancelled: return _red;
    }
  }

  Color get tint {
    switch (this) {
      case _RequestStatus.diagnosing: return _purpleBg;
      case _RequestStatus.waiting: return _amberBg;
      case _RequestStatus.progress: return const Color(0xFFE8EDF6);
      case _RequestStatus.done: return _greenBg;
      case _RequestStatus.cancelled: return _redBg;
    }
  }

  IconData get icon {
    switch (this) {
      case _RequestStatus.diagnosing: return Icons.chat_bubble_outline;
      case _RequestStatus.waiting: return Icons.schedule;
      case _RequestStatus.progress: return Icons.build_outlined;
      case _RequestStatus.done: return Icons.check_circle_outline;
      case _RequestStatus.cancelled: return Icons.cancel_outlined;
    }
  }
}

class _RepairRequest {
  final String id;
  final String title;
  final String date;
  final _RequestStatus status;

  const _RepairRequest(this.id, this.title, this.date, this.status);
}

const List<_RepairRequest> _requests = [
  _RepairRequest('1239', 'خلل في المايكرويف', '30/5/2026', _RequestStatus.done),
  _RepairRequest('4567', 'السخان معطل', '30/5/2026', _RequestStatus.progress),
  _RepairRequest('4578', 'Redmi Note 11S', '30/5/2026', _RequestStatus.waiting),
  _RepairRequest('5678', 'التلفاز لا يعمل', '30/5/2026', _RequestStatus.cancelled),
  _RepairRequest('0987', 'المكيف يصدر صوتاً', '30/5/2026', _RequestStatus.diagnosing),
];

class _Warranty {
  final String name;
  final String expiry;
  final String remaining;
  final bool expiring;
  final double progress;

  const _Warranty(this.name, this.expiry, this.remaining, this.expiring, this.progress);
}

const List<_Warranty> _warranties = [
  _Warranty('لابتوب Dell', '30/5/2026', 'متبقي شهر و 21 يوم', false, .72),
  _Warranty('هاتف Honor', '18/4/2026', 'متبقي 9 يوم', true, .25),
];

class HomeScreen extends StatefulWidget {
  final String userName;
  final String userEmail;
  final VoidCallback? onLogout;
  const HomeScreen({
    super.key,
    this.userName = '',
    this.userEmail = '',
    this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  String? _page;
  _RepairRequest? _request;
  _Warranty? _warranty;

  void _openPage(String page) => setState(() => _page = page);
  void _back() => setState(() => _page = null);
  void _selectTab(int index) => setState(() { _tab = index; _page = null; });

  void _openRequest(_RepairRequest request) {
    _request = request;
    _openPage('request');
  }

  void _openWarranty(_Warranty warranty) {
    _warranty = warranty;
    _openPage('warranty');
  }

  Widget _buildContent() {
    switch (_page) {
      case 'orders':
        return _OrdersPage(onOpen: _openRequest, onBack: _back);
      case 'warranties':
        return _WarrantiesPage(
          onDocument: _openWarranty,
          onMaintenance: (item) => showMsg(context, 'سيتم إنشاء طلب صيانة لـ ' + item.name),
          onBack: _back,
        );
      case 'notifications':
        return _NotificationsPage(onBack: _back);
      case 'request':
        return _RequestDetails(request: _request!, onBack: _back);
      case 'warranty':
        return _WarrantyDocument(warranty: _warranty!, onBack: _back);
      case 'chat':
        return _ChatPage(onBack: _back);
      case 'diagnosis':
        return _DiagnosisPage(onBack: _back);
      case 'newRequest':
        return _NewRequestPage(onBack: _back);
    }

    return IndexedStack(
      index: _tab,
      children: [
        _HomeTab(
          userName: widget.userName,
          onNotifications: () => _openPage('notifications'),
          onOrders: () => _openPage('orders'),
          onWarranties: () => _openPage('warranties'),
          onDiagnosis: () => _openPage('diagnosis'),
          onNewRequest: () => _openPage('newRequest'),
          onRequest: _openRequest,
          onWarranty: _openWarranty,
        ),
        _OrdersPage(onOpen: _openRequest, onBack: () => _selectTab(0)),
        _MessagesPage(onOpen: () => _openPage('chat')),
        _ProfilePage(
          userName: widget.userName,
          userEmail: widget.userEmail,
          onLogout: widget.onLogout,
          onWarranties: () => _openPage('warranties'),
          onNotifications: () => _openPage('notifications'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // System back closes a sub-page first, then returns to the first tab.
      canPop: _page == null && _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_page != null) {
          _back();
        } else if (_tab != 0) {
          _selectTab(0);
        }
      },
      child: Scaffold(
        backgroundColor: _background,
        body: SafeArea(bottom: false, child: _buildContent()),
        bottomNavigationBar: _BottomNav(
          selected: _page == null ? _tab : -1,
          onTap: _selectTab,
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onTap;

  const _BottomNav({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'الرئيسية'),
      (Icons.assignment_outlined, 'طلباتي'),
      (Icons.mail_outline_rounded, 'الرسائل'),
      (Icons.person_outline_rounded, 'حسابي'),
    ];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        decoration: const BoxDecoration(
          color: Color(0xFFE0E6F2),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final active = selected == index;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: InkWell(
                  borderRadius: BorderRadius.circular(26),
                  onTap: () => onTap(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 42,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : const Color(0xFFF5F7FB),
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(items[index].$1, size: 21,
                            color: active ? Colors.white : AppColors.navy),
                        if (!active) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              items[index].$2,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  final String userName;
  final VoidCallback onNotifications;
  final VoidCallback onOrders;
  final VoidCallback onWarranties;
  final VoidCallback onDiagnosis;
  final VoidCallback onNewRequest;
  final ValueChanged<_RepairRequest> onRequest;
  final ValueChanged<_Warranty> onWarranty;

  const _HomeTab({
    required this.userName,
    required this.onNotifications,
    required this.onOrders,
    required this.onWarranties,
    required this.onDiagnosis,
    required this.onNewRequest,
    required this.onRequest,
    required this.onWarranty,
  });

  @override
  Widget build(BuildContext context) {
    final activeRequest = _requests[1];
    final activeWarranty = _warranties[0];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
      children: [
        Row(
          textDirection: TextDirection.ltr,
          children: [
            IconButton(
              onPressed: onNotifications,
              tooltip: 'الإشعارات',
              icon: const Icon(Icons.notifications_none_rounded, color: AppColors.navy),
            ),
            IconButton(
              onPressed: onDiagnosis,
              tooltip: 'المساعد الذكي',
              icon: const Icon(Icons.auto_awesome, color: AppColors.primary),
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(userName.isEmpty ? 'أهلاً بك' : 'أهلاً ' + userName,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const Text('كيف حال احتياجاتك المنزلية اليوم؟',
                  style: TextStyle(color: AppColors.hint, fontSize: 12)),
              ],
            ),
            const SizedBox(width: 10),
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFFE4E9F5),
              child: Text(
                userName.isEmpty ? 'ل' : userName.substring(0, 1),
                style: const TextStyle(
                  color: AppColors.navy, fontSize: 22, fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 17),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: Color(0x120E3475), blurRadius: 12, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: const [
                  Expanded(
                    child: Text('ما المشكلة؟',
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  ),
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: Color(0xFFEAF0FF),
                    child: Icon(Icons.psychology_outlined, color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              const Text(
                'دع مساعدك الذي يشخّص العطل ويقترح حلولاً أولية بسيطة',
                textAlign: TextAlign.right,
                style: TextStyle(fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 14),
              PrimaryButton('بدء تشخيص جديد', onPressed: onDiagnosis),
              const SizedBox(height: 8),
              SecondaryButton(
                'طلب فني فوري',
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                onPressed: onNewRequest,
              ),
            ],
          ),
        ),
        const SizedBox(height: 23),
        _SectionTitle(title: 'أحدث الطلبات الجارية', onMore: onOrders),
        const SizedBox(height: 10),
        _RequestCard(request: activeRequest, onTap: () => onRequest(activeRequest)),
        const SizedBox(height: 21),
        _SectionTitle(title: 'أحدث ضمان نشط', onMore: onWarranties),
        const SizedBox(height: 10),
        _WarrantyCard(
          warranty: activeWarranty,
          onDocument: () => onWarranty(activeWarranty),
          onMaintenance: () => showMsg(context, 'سيتم إنشاء طلب صيانة للجهاز'),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final VoidCallback onMore;
  const _SectionTitle({required this.title, required this.onMore});

  @override
  Widget build(BuildContext context) => Row(
    textDirection: TextDirection.ltr,
    children: [
      TextButton.icon(
        onPressed: onMore,
        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 13),
        label: const Text('عرض المزيد'),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.navy,
          padding: EdgeInsets.zero,
          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      const Spacer(),
      Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
    ],
  );
}

class _PageHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  const _PageHeader({required this.title, this.onBack});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 16, 10),
    child: Row(
      children: [
        if (onBack != null)
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            color: AppColors.navy,
            tooltip: 'رجوع',
          )
        else
          const SizedBox(width: 48),
        const Spacer(),
        Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
      ],
    ),
  );
}

class _OrdersPage extends StatefulWidget {
  final ValueChanged<_RepairRequest> onOpen;
  final VoidCallback onBack;
  const _OrdersPage({required this.onOpen, required this.onBack});

  @override
  State<_OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<_OrdersPage> {
  final _search = TextEditingController();
  _RequestStatus? _filter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final list = _requests.where((request) {
      final matchText = request.id.contains(query) || request.title.toLowerCase().contains(query);
      final matchStatus = _filter == null || request.status == _filter;
      return matchText && matchStatus;
    }).toList();

    return Column(
      children: [
        _PageHeader(title: 'طلبات جارية', onBack: widget.onBack),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 11),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              hintText: 'ابحث برقم الطلب أو اسم الجهاز...',
              prefixIcon: const Icon(Icons.search, color: AppColors.hint),
              filled: true,
              fillColor: const Color(0xFFF0F3F8),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(children: [
            _filterChip('الكل', null),
            _filterChip('قيد التنفيذ', _RequestStatus.progress),
            _filterChip('بانتظار الموافقة', _RequestStatus.waiting),
            _filterChip('تم الإنجاز', _RequestStatus.done),
            _filterChip('ملغي', _RequestStatus.cancelled),
            _filterChip('جارِ التشخيص', _RequestStatus.diagnosing),
          ]),
        ),
        const SizedBox(height: 7),
        Expanded(
          child: list.isEmpty
            ? const Center(
                child: Text('لا توجد طلبات مطابقة',
                  style: TextStyle(color: AppColors.hint)),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _RequestCard(
                  request: list[i],
                  onTap: () => widget.onOpen(list[i]),
                ),
              ),
        ),
      ],
    );
  }

  Widget _filterChip(String label, _RequestStatus? status) {
    final selected = _filter == status;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 7),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _filter = status),
        backgroundColor: const Color(0xFFE8EDF6),
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: selected ? Colors.white : const Color(0xFF53627D),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
        side: BorderSide.none,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final _RepairRequest request;
  final VoidCallback onTap;
  const _RequestCard({required this.request, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Column(
        children: [
          Container(
            height: 4,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'طلب #' + request.id + ' - ' + request.title,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusPill(status: request.status),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    const Icon(Icons.open_in_full, size: 16, color: AppColors.navy),
                    const SizedBox(width: 6),
                    const Text('عرض التفاصيل',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text(request.date,
                      style: const TextStyle(color: Color(0xFF8A9BB8), fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _StatusPill extends StatelessWidget {
  final _RequestStatus status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(color: status.tint, borderRadius: BorderRadius.circular(24)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(status.icon, color: status.color, size: 14),
        const SizedBox(width: 4),
        Text(status.label,
          style: TextStyle(color: status.color, fontSize: 10, fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

class _WarrantiesPage extends StatefulWidget {
  final ValueChanged<_Warranty> onDocument;
  final ValueChanged<_Warranty> onMaintenance;
  final VoidCallback onBack;
  const _WarrantiesPage({
    required this.onDocument,
    required this.onMaintenance,
    required this.onBack,
  });

  @override
  State<_WarrantiesPage> createState() => _WarrantiesPageState();
}

class _WarrantiesPageState extends State<_WarrantiesPage> {
  final _search = TextEditingController();
  int _filter = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final list = _warranties.where((warranty) {
      final matchText = warranty.name.toLowerCase().contains(query);
      final matchFilter = _filter == 0 ||
          (_filter == 1 && !warranty.expiring) ||
          (_filter == 2 && warranty.expiring);
      return matchText && matchFilter;
    }).toList();

    return Column(
      children: [
        _PageHeader(title: 'ضمان نشط', onBack: widget.onBack),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              hintText: 'ابحث باسم الجهاز...',
              prefixIcon: const Icon(Icons.search, color: AppColors.hint),
              filled: true,
              fillColor: const Color(0xFFF0F3F8),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            _warrantyChip('الكل', 0),
            _warrantyChip('ضمان ساري', 1),
            _warrantyChip('ينتهي قريباً', 2),
          ]),
        ),
        const Divider(height: 18, color: _border),
        Expanded(
          child: list.isEmpty
            ? const Center(
                child: Text('لا توجد ضمانات مطابقة',
                  style: TextStyle(color: AppColors.hint)),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => _WarrantyCard(
                  warranty: list[i],
                  onDocument: () => widget.onDocument(list[i]),
                  onMaintenance: () => widget.onMaintenance(list[i]),
                ),
              ),
        ),
      ],
    );
  }

  Widget _warrantyChip(String label, int value) {
    final selected = _filter == value;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: ChoiceChip(
          label: SizedBox(
            width: double.infinity,
            child: Text(label, textAlign: TextAlign.center),
          ),
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => setState(() => _filter = value),
          backgroundColor: const Color(0xFFE8EDF6),
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: selected ? Colors.white : const Color(0xFF53627D),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
          shape: const StadiumBorder(),
          side: BorderSide.none,
          visualDensity: VisualDensity.compact,
        ),
      ),
    );
  }
}

class _WarrantyCard extends StatelessWidget {
  final _Warranty warranty;
  final VoidCallback onDocument;
  final VoidCallback onMaintenance;
  const _WarrantyCard({
    required this.warranty,
    required this.onDocument,
    required this.onMaintenance,
  });

  @override
  Widget build(BuildContext context) {
    final color = warranty.expiring ? _amber : _green;
    final tint = warranty.expiring ? const Color(0xFFFFFDF5) : const Color(0xFFFCFDFE);
    return Container(
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E9F1)),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Container(height: 4, color: color),
            Padding(
              padding: const EdgeInsets.fromLTRB(15, 13, 15, 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        warranty.expiring
                            ? Icons.warning_amber_rounded
                            : Icons.verified_user_outlined,
                        color: color,
                        size: 22,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: warranty.expiring ? _amberBg : _greenBg,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: color.withOpacity(.25)),
                        ),
                        child: Text(
                          warranty.expiring ? 'ينتهي قريباً' : 'ساري ✓',
                          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(warranty.name,
                        style: const TextStyle(
                          color: AppColors.navy, fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(width: 9),
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          color: warranty.expiring ? _amberBg : _greenBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          warranty.name.contains('لابتوب')
                              ? Icons.laptop_mac_outlined
                              : Icons.phone_iphone_rounded,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 22, color: _border),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: warranty.expiring ? const Color(0xFFFFE8A6) : _greenBg,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text('(' + warranty.remaining + ')',
                          style: TextStyle(color: color, fontSize: 10)),
                      ),
                      const Spacer(),
                      Text('صالح حتى: ' + warranty.expiry,
                        style: const TextStyle(fontSize: 11, color: AppColors.navy)),
                    ],
                  ),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: warranty.progress,
                      minHeight: 6,
                      backgroundColor: warranty.expiring
                          ? const Color(0xFFFFE8A6)
                          : const Color(0xFFD9F3E8),
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      OutlinedButton(
                        onPressed: onMaintenance,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          side: const BorderSide(color: _border),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        ),
                        child: const Text('طلب صيانة', style: TextStyle(fontSize: 11)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: SizedBox(
                          height: 38,
                          child: FilledButton.icon(
                            onPressed: onDocument,
                            icon: const Icon(Icons.description_outlined, size: 15),
                            label: const Text('عرض وثيقة الضمان',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessagesPage extends StatefulWidget {
  final VoidCallback onOpen;
  const _MessagesPage({required this.onOpen});
  @override
  State<_MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<_MessagesPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const names = ['أحمد المنصور', 'أحمد المنصور', 'أحمد المنصور', 'أحمد المنصور', 'أحمد المنصور'];
    final list = names.where((name) => name.contains(_search.text.trim())).toList();

    return Column(
      children: [
        const _PageHeader(title: 'المحادثات'),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              hintText: 'بحث...',
              prefixIcon: const Icon(Icons.search, size: 19),
              filled: true,
              fillColor: const Color(0xFFF0F2F5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 18, endIndent: 18),
            itemBuilder: (_, i) => ListTile(
              onTap: widget.onOpen,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              leading: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(i < 3 ? '11:46 ص' : 'أمس',
                    style: const TextStyle(color: AppColors.hint, fontSize: 10)),
                  if (i == 0) ...[
                    const SizedBox(height: 7),
                    const CircleAvatar(radius: 4, backgroundColor: AppColors.primary),
                  ],
                ],
              ),
              title: Text(list[i], textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              subtitle: const Text('ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: AppColors.navy)),
              trailing: const CircleAvatar(
                radius: 27,
                backgroundColor: Color(0xFFE5EAF3),
                child: Icon(Icons.person, color: AppColors.navy, size: 30),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfilePage extends StatelessWidget {
  final String userName;
  final String userEmail;
  final VoidCallback? onLogout;
  final VoidCallback onWarranties;
  final VoidCallback onNotifications;
  const _ProfilePage({
    required this.userName,
    required this.userEmail,
    required this.onWarranties,
    required this.onNotifications,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
          ),
          child: Column(
            children: [
              const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text('حسابي',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () => showMsg(context, 'تعديل الملف الشخصي غير مربوط بعد'),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('تعديل'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(userName.isEmpty ? 'عميل YalaFix' : userName,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(userEmail.isEmpty ? 'لم يتم تحديد البريد الإلكتروني' : userEmail,
                        style: const TextStyle(color: Color(0xFFD4DDF2), fontSize: 12)),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
                    child: const CircleAvatar(
                      radius: 31,
                      backgroundColor: Color(0xFFE6EAF3),
                      child: Text('ل', style: TextStyle(fontSize: 29, color: AppColors.navy)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const Row(
                children: [
                  Expanded(child: _MetricCard(number: '4', label: 'ضمان نشط',
                    icon: Icons.verified_user_outlined, color: _amber)),
                  SizedBox(width: 8),
                  Expanded(child: _MetricCard(number: '7', label: 'طلبات جارية',
                    icon: Icons.access_time, color: AppColors.primary)),
                  SizedBox(width: 8),
                  Expanded(child: _MetricCard(number: '2', label: 'طلبات مكتملة',
                    icon: Icons.check_circle_outline, color: _green)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              _ProfileRow(icon: Icons.language, title: 'اللغة', subtitle: 'العربية',
                onTap: () => showMsg(context, 'اللغة الحالية: العربية')),
              const SizedBox(height: 10),
              _ProfileRow(icon: Icons.fact_check_outlined, title: 'ضماناتي وطلبات الكفالة',
                badge: '1 نشط', onTap: onWarranties),
              const SizedBox(height: 10),
              _ProfileRow(icon: Icons.location_on_outlined, title: 'موقعي الحالي',
                subtitle: 'حمص / مصياف',
                onTap: () => showMsg(context, 'إدارة العناوين غير مربوطة بعد')),
              const SizedBox(height: 10),
              _ProfileRow(icon: Icons.help_outline_rounded, title: 'الدعم والمساعدة',
                onTap: () => showMsg(context, 'سيتم إضافة مركز المساعدة')),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: onLogout ?? () => showMsg(context, 'لا توجد جلسة مسجلة للخروج منها'),
                  icon: const Icon(Icons.logout, size: 17),
                  label: const Text('تسجيل الخروج'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _red,
                    side: const BorderSide(color: _red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onNotifications,
                icon: const Icon(Icons.notifications_none, size: 17),
                label: const Text('الإشعارات'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String number;
  final String label;
  final IconData icon;
  final Color color;
  const _MetricCard({
    required this.number,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: 102,
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      boxShadow: const [
        BoxShadow(color: Color(0x22000000), blurRadius: 4, offset: Offset(0, 2)),
      ],
    ),
    child: Column(
      children: [
        Icon(icon, color: color, size: 19),
        const SizedBox(height: 4),
        Text(number, style: const TextStyle(
          color: AppColors.navy, fontSize: 22, fontWeight: FontWeight.w800)),
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.hint, fontSize: 10)),
      ],
    ),
  );
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? badge;
  final VoidCallback onTap;
  const _ProfileRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.badge,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(10),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFDCE3EF)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.chevron_left, color: AppColors.navy),
            const Spacer(),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(color: _amberBg, borderRadius: BorderRadius.circular(12)),
                child: Text(badge!, style: const TextStyle(color: _amber, fontSize: 10)),
              ),
            if (subtitle != null) ...[
              const SizedBox(width: 8),
              Text(subtitle!, style: const TextStyle(color: Color(0xFF8A9BB8), fontSize: 11)),
            ],
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(width: 10),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF2F8),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: AppColors.primary, size: 22),
            ),
          ],
        ),
      ),
    ),
  );
}

class _NotificationsPage extends StatefulWidget {
  final VoidCallback onBack;
  const _NotificationsPage({required this.onBack});
  @override
  State<_NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<_NotificationsPage> {
  bool _readAll = false;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _PageHeader(title: 'الإشعارات', onBack: widget.onBack),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 18, bottom: 12),
          child: FilledButton.icon(
            onPressed: () => setState(() => _readAll = true),
            icon: const Icon(Icons.check, size: 16),
            label: Text(_readAll ? 'تمت قراءة الكل' : 'قراءة الكل'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ),
      const Expanded(
        child: ColoredBox(
          color: _background,
          child: Center(
            child: Text('لا توجد إشعارات جديدة',
              style: TextStyle(color: AppColors.hint, fontSize: 14)),
          ),
        ),
      ),
    ],
  );
}

class _RequestDetails extends StatelessWidget {
  final _RepairRequest request;
  final VoidCallback onBack;
  const _RequestDetails({required this.request, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final steps = [
      ('تم استلام الطلب', true),
      ('جارِ تشخيص المشكلة', request.status != _RequestStatus.waiting),
      ('تحديد الفني والتكلفة',
        request.status == _RequestStatus.progress || request.status == _RequestStatus.done),
      ('تنفيذ أعمال الصيانة', request.status == _RequestStatus.done),
      ('إتمام الطلب والضمان', request.status == _RequestStatus.done),
    ];

    return Column(
      children: [
        _PageHeader(title: 'تفاصيل الطلب #' + request.id, onBack: onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _StatusPill(status: request.status),
                    const SizedBox(height: 12),
                    Text(request.title,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('رقم الطلب: #' + request.id,
                      style: const TextStyle(color: AppColors.hint, fontSize: 12)),
                    const Divider(height: 24),
                    const _InfoLine(label: 'تاريخ الطلب', value: '30/5/2026'),
                    const _InfoLine(label: 'نوع الخدمة', value: 'صيانة منزلية'),
                    const _InfoLine(label: 'طريقة الدفع', value: 'نقداً بعد الإنجاز'),
                    const _InfoLine(label: 'الفني', value: 'أحمد المنصور'),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text('تقدم الطلب',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  children: List.generate(steps.length, (i) {
                    final done = steps[i].$2;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
                              color: done ? _green : const Color(0xFFB6C0D0), size: 21),
                            if (i != steps.length - 1)
                              Container(width: 2, height: 28, color: _border),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2, bottom: 24),
                            child: Text(
                              steps[i].$1,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: done ? AppColors.navy : AppColors.hint,
                                fontSize: 13,
                                fontWeight: done ? FontWeight.w700 : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton('مراسلة الفني',
                onPressed: () => showMsg(context, 'انتقل إلى تبويب الرسائل للتواصل مع الفني')),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;
  const _InfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Text(value, style: const TextStyle(fontSize: 12, color: AppColors.navy)),
        const Spacer(),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.hint)),
      ],
    ),
  );
}

class _WarrantyDocument extends StatelessWidget {
  final _Warranty warranty;
  final VoidCallback onBack;
  const _WarrantyDocument({required this.warranty, required this.onBack});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _PageHeader(title: 'وثيقة الضمان', onBack: onBack),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: _border),
              ),
              child: Column(
                children: [
                  const Icon(Icons.verified_user_outlined, color: _green, size: 52),
                  const SizedBox(height: 12),
                  const Text('Yala Fix',
                    style: TextStyle(color: AppColors.primary, fontSize: 22, fontWeight: FontWeight.w800)),
                  const Text('وثيقة ضمان إلكترونية', style: TextStyle(color: AppColors.hint)),
                  const Divider(height: 30),
                  _InfoLine(label: 'الجهاز', value: warranty.name),
                  _InfoLine(label: 'تاريخ انتهاء الضمان', value: warranty.expiry),
                  const _InfoLine(label: 'مدة الضمان', value: '30 يوماً بعد الإصلاح'),
                  const _InfoLine(label: 'حالة الوثيقة', value: 'موثّقة إلكترونياً'),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: _greenBg, borderRadius: BorderRadius.circular(10)),
                    child: const Text(
                      'احتفظ بهذه الوثيقة لإثبات الضمان عند طلب خدمة ما بعد الصيانة.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _green, fontSize: 12, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ChatPage extends StatefulWidget {
  final VoidCallback onBack;
  const _ChatPage({required this.onBack});
  @override
  State<_ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<_ChatPage> {
  final _message = TextEditingController();
  final List<String> _sent = [];

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _PageHeader(title: 'أحمد المنصور', onBack: widget.onBack),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _ChatBubble(text: 'مرحباً، أنا الفني المسؤول عن طلب الصيانة.', mine: false),
            const _ChatBubble(text: 'متى يمكنك الوصول؟', mine: true),
            const _ChatBubble(text: 'ممتاز جداً، سأتصل بك فور وصولي للبوابة.', mine: false),
            for (final message in _sent)
              _ChatBubble(text: message, mine: true),
          ],
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  if (_message.text.trim().isEmpty) return;
                  setState(() {
                    _sent.add(_message.text.trim());
                    _message.clear();
                  });
                },
                icon: const Icon(Icons.send_rounded, color: AppColors.primary),
              ),
              Expanded(
                child: TextField(
                  controller: _message,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    hintText: 'اكتب رسالتك...',
                    filled: true,
                    fillColor: const Color(0xFFF0F2F5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.attach_file, color: AppColors.hint),
            ],
          ),
        ),
      ),
    ],
  );
}

class _ChatBubble extends StatelessWidget {
  final String text;
  final bool mine;
  const _ChatBubble({required this.text, required this.mine});

  @override
  Widget build(BuildContext context) => Align(
    alignment: mine ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      constraints: const BoxConstraints(maxWidth: 280),
      decoration: BoxDecoration(
        color: mine ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        textAlign: TextAlign.right,
        style: TextStyle(color: mine ? Colors.white : AppColors.navy, fontSize: 13),
      ),
    ),
  );
}

class _DiagnosisPage extends StatelessWidget {
  final VoidCallback onBack;
  const _DiagnosisPage({required this.onBack});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _PageHeader(title: 'تشخيص العطل', onBack: onBack),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              child: const Column(
                children: [
                  Icon(Icons.auto_awesome, size: 44, color: AppColors.primary),
                  SizedBox(height: 12),
                  Text('صف لنا المشكلة التي تواجهك',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                  SizedBox(height: 7),
                  Text(
                    'اكتب وصفاً واضحاً للعطل، ويمكنك إضافة صورة للجهاز للمساعدة في التشخيص.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.hint, height: 1.5, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const TextField(
              minLines: 4,
              maxLines: 6,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: 'اشرح المشكلة بالتفصيل...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderSide: BorderSide(color: _border)),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => showMsg(context, 'إرفاق الصور يحتاج إلى تفعيل الكاميرا والمعرض'),
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('إضافة صورة للجهاز'),
            ),
            const SizedBox(height: 18),
            PrimaryButton('بدء التشخيص',
              onPressed: () => showMsg(context, 'التشخيص الذكي يحتاج إلى ربط خدمة الذكاء الاصطناعي')),
          ],
        ),
      ),
    ],
  );
}

class _NewRequestPage extends StatelessWidget {
  final VoidCallback onBack;
  const _NewRequestPage({required this.onBack});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _PageHeader(title: 'طلب فني فوري', onBack: onBack),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text('ما نوع الخدمة التي تحتاجها؟',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            const TextField(
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                labelText: 'نوع الجهاز أو الخدمة',
                hintText: 'مثال: صيانة سخان الماء',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            const TextField(
              minLines: 3,
              maxLines: 5,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                labelText: 'وصف المشكلة',
                hintText: 'اكتب تفاصيل المشكلة...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            PrimaryButton('إرسال طلب الصيانة',
              onPressed: () => showMsg(context, 'إرسال الطلب يتطلب ربط الخادم')),
          ],
        ),
      ),
    ],
  );
}
