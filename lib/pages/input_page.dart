import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/daily_record.dart';
import '../services/storage_service.dart';
import '../services/translation_service.dart';
import '../theme/app_theme.dart';
import '../widgets/elegant_card.dart';

class InputPage extends StatefulWidget {
  final DateTime? initialDate;

  const InputPage({super.key, this.initialDate});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _QuestionStep {
  final String prompt;
  final List<_Option>? options;
  final bool isTextInput;
  final bool isNumberInput;
  final bool isDatePicker;
  final TextEditingController? controller;
  final bool isSlider;
  final int Function()? sliderGetter;
  final ValueChanged<int>? sliderSetter;
  final bool isMyEffortOptions;
  final bool isHerEffortOptions;

  _QuestionStep({
    required this.prompt,
    this.options,
    this.isTextInput = false,
    this.isNumberInput = false,
    this.isDatePicker = false,
    this.controller,
    this.isSlider = false,
    this.sliderGetter,
    this.sliderSetter,
    this.isMyEffortOptions = false,
    this.isHerEffortOptions = false,
  });
}

class _Option {
  final String label;
  final List<Color> colors;
  final VoidCallback onSelect;

  _Option({
    required this.label,
    required this.colors,
    required this.onSelect,
  });
}

class _InputPageState extends State<InputPage> {
  final StorageService _storage = Get.find<StorageService>();
  final LanguageController _langCtrl = Get.find<LanguageController>();

  late DateTime _selectedDate;
  int _currentStep = 0;
  bool _isCompleting = false;

  // answers
  bool initiatedChat = false;
  bool receivedChat = false;
  int seriousReply = 1;
  int replyLatency = 1;
  bool hasDate = false;
  bool physicalContact = false;

  bool myEffortMoney = false;
  bool myEffortGift = false;
  bool myEffortEmotional = false;
  bool myEffortOther = false;
  bool herEffortMoney = false;
  bool herEffortGift = false;
  bool herEffortEmotional = false;
  bool herEffortOther = false;
  bool myEffortParent = false;
  bool herEffortParent = false;

  final TextEditingController _myMoneyCtrl = TextEditingController();
  final TextEditingController _myGiftCtrl = TextEditingController();
  final TextEditingController _herMoneyCtrl = TextEditingController();
  final TextEditingController _herGiftCtrl = TextEditingController();
  final TextEditingController _myOtherCtrl = TextEditingController();
  final TextEditingController _herOtherCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  late List<_QuestionStep> _steps;
  late int _idxMyParent,
      _idxMyMoney,
      _idxMyGift,
      _idxMyOther,
      _idxHerParent,
      _idxHerMoney,
      _idxHerGift,
      _idxHerOther;

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _buildSteps();
  }

  @override
  void dispose() {
    _myMoneyCtrl.dispose();
    _myGiftCtrl.dispose();
    _herMoneyCtrl.dispose();
    _herGiftCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _buildSteps() {
    _steps = [
      _QuestionStep(
        prompt: 'select_date'.tr,
        isDatePicker: true,
      ),
      _QuestionStep(
        prompt: 'q_did_she_initiate'.tr,
        options: [
          _Option(
            label: 'yes'.tr,
            colors: AppGradients.high,
            onSelect: () => receivedChat = true,
          ),
          _Option(
            label: 'no'.tr,
            colors: AppGradients.neutral,
            onSelect: () => receivedChat = false,
          ),
        ],
      ),
      _QuestionStep(
        prompt: 'q_did_you_initiate'.tr,
        options: [
          _Option(
            label: 'yes'.tr,
            colors: AppGradients.mid,
            onSelect: () => initiatedChat = true,
          ),
          _Option(
            label: 'no'.tr,
            colors: AppGradients.high,
            onSelect: () => initiatedChat = false,
          ),
        ],
      ),
      _QuestionStep(
        prompt: 'q_reply_quality'.tr,
        isSlider: true,
        sliderGetter: () => seriousReply,
        sliderSetter: (v) => seriousReply = v,
      ),
      _QuestionStep(
        prompt: 'q_reply_speed'.tr,
        isSlider: true,
        sliderGetter: () => replyLatency,
        sliderSetter: (v) => replyLatency = v,
      ),
      _QuestionStep(
        prompt: 'q_did_meet'.tr,
        options: [
          _Option(
            label: 'met'.tr,
            colors: AppGradients.high,
            onSelect: () => hasDate = true,
          ),
          _Option(
            label: 'no'.tr,
            colors: AppGradients.neutral,
            onSelect: () => hasDate = false,
          ),
        ],
      ),
      _QuestionStep(
        prompt: 'q_physical_contact'.tr,
        options: [
          _Option(
            label: 'had'.tr,
            colors: AppGradients.high,
            onSelect: () => physicalContact = true,
          ),
          _Option(
            label: 'no'.tr,
            colors: AppGradients.neutral,
            onSelect: () => physicalContact = false,
          ),
        ],
      ),
      // My effort parent
      _QuestionStep(
        prompt: 'q_your_effort'.tr,
        options: [
          _Option(
            label: 'yes'.tr,
            colors: AppGradients.mid,
            onSelect: () => myEffortParent = true,
          ),
          _Option(
            label: 'no'.tr,
            colors: AppGradients.high,
            onSelect: () => myEffortParent = false,
          ),
        ],
      ),
      // My effort options
      _QuestionStep(
        prompt: 'q_your_effort_type'.tr,
        isMyEffortOptions: true,
      ),
      _QuestionStep(
        prompt: 'q_money_amount'.tr,
        isNumberInput: true,
        controller: _myMoneyCtrl,
      ),
      _QuestionStep(
        prompt: 'q_gift_name'.tr,
        isTextInput: true,
        controller: _myGiftCtrl,
      ),
      _QuestionStep(
        prompt: 'q_other_effort'.tr,
        isTextInput: true,
        controller: _myOtherCtrl,
      ),
      // Her effort parent
      _QuestionStep(
        prompt: 'q_her_effort'.tr,
        options: [
          _Option(
            label: 'yes'.tr,
            colors: AppGradients.mid,
            onSelect: () => herEffortParent = true,
          ),
          _Option(
            label: 'no'.tr,
            colors: AppGradients.high,
            onSelect: () => herEffortParent = false,
          ),
        ],
      ),
      // Her effort options
      _QuestionStep(
        prompt: 'q_her_effort_type'.tr,
        isHerEffortOptions: true,
      ),
      _QuestionStep(
        prompt: 'q_her_money'.tr,
        isNumberInput: true,
        controller: _herMoneyCtrl,
      ),
      _QuestionStep(
        prompt: 'q_her_gift'.tr,
        isTextInput: true,
        controller: _herGiftCtrl,
      ),
      _QuestionStep(
        prompt: 'q_her_other'.tr,
        isTextInput: true,
        controller: _herOtherCtrl,
      ),
      // Note
      _QuestionStep(
        prompt: 'q_note'.tr,
        isTextInput: true,
        controller: _noteCtrl,
      ),
    ];

    _idxMyParent = 7;
    _idxMyMoney = 9;
    _idxMyGift = 10;
    _idxMyOther = 11;
    _idxHerParent = 12;
    _idxHerMoney = 14;
    _idxHerGift = 15;
    _idxHerOther = 16;
  }

  @override
  Widget build(BuildContext context) {
    final total = _steps.length;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, size: 20),
          color: AppColors.textPrimary,
          onPressed: () => Get.back(),
        ),
        title: Text(
          'input_title'.tr,
          style: AppTextStyles.headline.copyWith(color: AppColors.textPrimary),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: _progressBar(total),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: _isCompleting
                    ? _buildCompleting()
                    : _buildStep(_steps[_currentStep]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _progressBar(int total) {
    final progress = (_currentStep + 1) / total;
    return Container(
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: MediaQuery.of(context).size.width * progress * 0.85,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: AppGradients.high),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(_QuestionStep step) {
    return Padding(
      key: ValueKey(step.prompt),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            step.prompt,
            textAlign: TextAlign.center,
            style: AppTextStyles.headline.copyWith(
              color: AppColors.textPrimary,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 40),
          if (step.isDatePicker)
            _buildDatePicker()
          else if (step.isSlider && step.sliderGetter != null && step.sliderSetter != null)
            _buildSliderStep(step)
          else if (step.isMyEffortOptions)
            _buildEffortOptions(isMine: true)
          else if (step.isHerEffortOptions)
            _buildEffortOptions(isMine: false)
          else if (step.isTextInput || step.isNumberInput)
            _buildTextInput(step)
          else if (step.options != null)
            _buildOptions(step.options!)
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ElegantCard(
          radius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Text(
            _formatDate(_selectedDate),
            style: AppTextStyles.title.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElegantButton(
              label: 'select_date'.tr,
              gradientColors: AppGradients.neutral,
              onTap: _pickDate,
              isOutlined: true,
            ),
            const SizedBox(width: 16),
            ElegantButton(
              label: 'continue'.tr,
              gradientColors: AppGradients.high,
              onTap: _nextStep,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSliderStep(_QuestionStep step) {
    final value = step.sliderGetter!();
    final emoji = _levelEmoji(value);
    final colors = _levelGradient(value);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          emoji,
          style: const TextStyle(fontSize: 56),
        ),
        const SizedBox(height: 8),
        Text(
          _levelLabel(value),
          style: AppTextStyles.callout.copyWith(
            color: colors.first,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: colors.first,
              inactiveTrackColor: AppColors.divider,
              thumbColor: colors.first,
              overlayColor: colors.first.withOpacity(0.2),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
            ),
            child: Slider(
              value: value.toDouble().clamp(1, 5),
              min: 1,
              max: 5,
              divisions: 4,
              onChanged: (v) {
                final snapped = v.round().clamp(1, 5);
                setState(() => step.sliderSetter!(snapped));
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('very_good'.tr, style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary)),
            Text('very_bad'.tr, style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary)),
          ],
        ),
        const SizedBox(height: 32),
        ElegantButton(
          label: 'continue'.tr,
          gradientColors: colors,
          onTap: _nextStep,
        ),
      ],
    );
  }

  Widget _buildEffortOptions({required bool isMine}) {
    final money = isMine ? myEffortMoney : herEffortMoney;
    final gift = isMine ? myEffortGift : herEffortGift;
    final emotional = isMine ? myEffortEmotional : herEffortEmotional;
    final other = isMine ? myEffortOther : herEffortOther;
    final moneyCtrl = isMine ? _myMoneyCtrl : _herMoneyCtrl;
    final giftCtrl = isMine ? _myGiftCtrl : _herGiftCtrl;
    final otherCtrl = isMine ? _myOtherCtrl : _herOtherCtrl;

    void toggleMoney() => setState(() {
          if (isMine) {
            myEffortMoney = !myEffortMoney;
            if (!myEffortMoney) moneyCtrl.clear();
          } else {
            herEffortMoney = !herEffortMoney;
            if (!herEffortMoney) moneyCtrl.clear();
          }
        });
    void toggleGift() => setState(() {
          if (isMine) {
            myEffortGift = !myEffortGift;
            if (!myEffortGift) giftCtrl.clear();
          } else {
            herEffortGift = !herEffortGift;
            if (!herEffortGift) giftCtrl.clear();
          }
        });
    void toggleEmotional() => setState(() {
          if (isMine) {
            myEffortEmotional = !myEffortEmotional;
          } else {
            herEffortEmotional = !herEffortEmotional;
          }
        });
    void toggleOther() => setState(() {
          if (isMine) {
            myEffortOther = !myEffortOther;
            if (!myEffortOther) otherCtrl.clear();
          } else {
            herEffortOther = !herEffortOther;
            if (!herEffortOther) otherCtrl.clear();
          }
        });

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              _effortChip('money'.tr, money, toggleMoney),
              _effortChip('gift'.tr, gift, toggleGift),
              _effortChip('emotional'.tr, emotional, toggleEmotional),
              _effortChip('other'.tr, other, toggleOther),
            ],
          ),
          const SizedBox(height: 20),
          if (money)
            _effortInput(moneyCtrl, 'amount_hint'.tr, isNumber: true),
          if (gift)
            _effortInput(giftCtrl, 'gift_hint'.tr),
          if (other)
            _effortInput(otherCtrl, 'other_hint'.tr),
          const SizedBox(height: 24),
          ElegantButton(
            label: 'continue'.tr,
            gradientColors: AppGradients.high,
            onTap: _nextStep,
          ),
        ],
      ),
    );
  }

  Widget _effortChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppGradients.high.first : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? AppGradients.high.first : AppColors.border,
            width: 1.5,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppGradients.high.first.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: AppTextStyles.callout.copyWith(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _effortInput(TextEditingController ctrl, String hint, {bool isNumber = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElegantCard(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: TextField(
          controller: ctrl,
          keyboardType: isNumber
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: hint,
            hintStyle: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
          ),
        ),
      ),
    );
  }

  Widget _buildTextInput(_QuestionStep step) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ElegantCard(
          radius: 16,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: TextField(
            controller: step.controller,
            style: AppTextStyles.body.copyWith(color: AppColors.textPrimary),
            maxLines: step.isTextInput ? 4 : 1,
            keyboardType: step.isNumberInput
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: step.isNumberInput ? 'enter_number'.tr : 'enter_content'.tr,
              hintStyle: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
            ),
          ),
        ),
        const SizedBox(height: 32),
        ElegantButton(
          label: 'continue'.tr,
          gradientColors: AppGradients.high,
          onTap: _nextStep,
        ),
      ],
    );
  }

  Widget _buildOptions(List<_Option> options) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      runSpacing: 16,
      children: options
          .map((o) => ElegantButton(
                label: o.label,
                gradientColors: o.colors,
                onTap: () => _handleOption(o),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              ))
          .toList(),
    );
  }

  Widget _buildCompleting() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: AppGradients.high),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppGradients.high.first.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'saving'.tr,
            style: AppTextStyles.title.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleOption(_Option option) async {
    option.onSelect();
    if (_currentStep == _idxMyParent && !myEffortParent) {
      _clearMyEffort();
      setState(() => _currentStep = _idxHerParent);
      return;
    }
    if (_currentStep == _idxHerParent && !herEffortParent) {
      _clearHerEffort();
      setState(() => _currentStep = _steps.length - 1);
      return;
    }
    _nextStep();
  }

  void _nextStep() {
    int next = _currentStep + 1;
    while (next < _steps.length) {
      // Always skip individual input steps - they're now handled inline in effort options
      if (next == _idxMyMoney || next == _idxMyGift || next == _idxMyOther ||
          next == _idxHerMoney || next == _idxHerGift || next == _idxHerOther) {
        next++;
        continue;
      }
      break;
    }

    if (next < _steps.length) {
      setState(() => _currentStep = next);
    } else {
      _completeFlow();
    }
  }

  Future<void> _completeFlow() async {
    setState(() => _isCompleting = true);
    await Future.delayed(const Duration(milliseconds: 800));
    await _onSubmit();
  }

  Future<void> _onSubmit() async {
    final existingId = _storage.findRecordIdByDate(_selectedDate);
    final recordId = existingId ?? _generateId();

    final double myMoney =
        double.tryParse(_myMoneyCtrl.text.trim().isEmpty ? '0' : _myMoneyCtrl.text.trim()) ?? 0;
    final double herMoney =
        double.tryParse(_herMoneyCtrl.text.trim().isEmpty ? '0' : _herMoneyCtrl.text.trim()) ?? 0;

    final record = DailyRecord(
      id: recordId,
      date: _selectedDate,
      initiatedChat: initiatedChat,
      receivedChat: receivedChat,
      replyLatency: replyLatency,
      hasDate: hasDate,
      physicalContact: physicalContact,
      financialCost: 0,
      note: [
        _noteCtrl.text.trim(),
        if (myEffortOther) '我其他:${_myOtherCtrl.text.trim()}',
        if (herEffortOther) '她其他:${_herOtherCtrl.text.trim()}',
      ].where((e) => e.isNotEmpty).join(' | '),
      calculatedScore: 0,
      seriousReply: seriousReply,
      unilateralEffort: myEffortMoney ||
          myEffortGift ||
          myEffortEmotional ||
          herEffortMoney ||
          herEffortGift ||
          herEffortEmotional,
      effortMoney: myEffortMoney || herEffortMoney,
      effortMoneyAmount: myMoney + herMoney,
      effortGift: myEffortGift || herEffortGift,
      effortGiftName: '${_myGiftCtrl.text.trim()} ${_herGiftCtrl.text.trim()}'.trim(),
      effortEmotional: myEffortEmotional || herEffortEmotional,
      myEffort: myEffortMoney || myEffortGift || myEffortEmotional,
      herEffort: herEffortMoney || herEffortGift || herEffortEmotional,
      myEffortMoney: myEffortMoney,
      myEffortMoneyAmount: myMoney,
      myEffortGift: myEffortGift,
      myEffortGiftName: _myGiftCtrl.text.trim(),
      myEffortEmotional: myEffortEmotional,
      herEffortMoney: herEffortMoney,
      herEffortMoneyAmount: herMoney,
      herEffortGift: herEffortGift,
      herEffortGiftName: _herGiftCtrl.text.trim(),
      herEffortEmotional: herEffortEmotional,
    );

    final score = record.calculateScore();
    final saved = DailyRecord(
      id: record.id,
      date: record.date,
      initiatedChat: record.initiatedChat,
      receivedChat: record.receivedChat,
      replyLatency: record.replyLatency,
      hasDate: record.hasDate,
      physicalContact: record.physicalContact,
      financialCost: record.financialCost,
      note: record.note,
      calculatedScore: score,
      seriousReply: record.seriousReply,
      unilateralEffort: record.unilateralEffort,
      effortMoney: record.effortMoney,
      effortMoneyAmount: record.effortMoneyAmount,
      effortGift: record.effortGift,
      effortGiftName: record.effortGiftName,
      effortEmotional: record.effortEmotional,
      myEffort: record.myEffort,
      herEffort: record.herEffort,
      myEffortMoney: record.myEffortMoney,
      myEffortMoneyAmount: record.myEffortMoneyAmount,
      myEffortGift: record.myEffortGift,
      myEffortGiftName: record.myEffortGiftName,
      myEffortEmotional: record.myEffortEmotional,
      herEffortMoney: record.herEffortMoney,
      herEffortMoneyAmount: record.herEffortMoneyAmount,
      herEffortGift: record.herEffortGift,
      herEffortGiftName: record.herEffortGiftName,
      herEffortEmotional: record.herEffortEmotional,
    );

    await _storage.saveRecord(saved);
    if (!mounted) return;
    Get.back(result: saved);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 1);
    final lastDate = now;

    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'select_date'.tr,
      cancelText: _langCtrl.isChinese ? '取消' : 'Cancel',
      confirmText: _langCtrl.isChinese ? '确定' : 'OK',
    );

    if (picked != null) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  String _formatDate(DateTime date) {
    if (_langCtrl.isChinese) {
      return '${date.year}年${date.month}月${date.day}日';
    } else {
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }

  String _generateId() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }

  String _levelEmoji(int level) {
    switch (level) {
      case 5:
        return '😔';
      case 4:
        return '😕';
      case 3:
        return '😐';
      case 2:
        return '🙂';
      default:
        return '😊';
    }
  }

  String _levelLabel(int level) {
    switch (level) {
      case 5:
        return 'bad'.tr;
      case 4:
        return 'poor'.tr;
      case 3:
        return 'okay'.tr;
      case 2:
        return 'good'.tr;
      default:
        return 'very_good'.tr;
    }
  }

  List<Color> _levelGradient(int level) {
    if (level >= 5) return AppGradients.low;
    if (level >= 3) return AppGradients.mid;
    return AppGradients.high;
  }

  void _clearMyEffort() {
    myEffortParent = false;
    myEffortMoney = false;
    myEffortGift = false;
    myEffortEmotional = false;
    myEffortOther = false;
    _myMoneyCtrl.clear();
    _myGiftCtrl.clear();
    _myOtherCtrl.clear();
  }

  void _clearHerEffort() {
    herEffortParent = false;
    herEffortMoney = false;
    herEffortGift = false;
    herEffortEmotional = false;
    herEffortOther = false;
    _herMoneyCtrl.clear();
    _herGiftCtrl.clear();
    _herOtherCtrl.clear();
  }
}
