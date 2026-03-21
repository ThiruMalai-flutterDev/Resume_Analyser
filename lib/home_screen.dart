// lib/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import 'ai_service.dart';
import 'result_model.dart';

// ─── Design Tokens (ChatGPT v4.5 dark palette) ────────────────────────────────
const _kBgBase = Color(0xFF212121);
const _kSidebar = Color(0xFF171717);
const _kSurface = Color(0xFF2F2F2F);
const _kSurfaceHover = Color(0xFF383838);
const _kBorder = Color(0xFF3D3D3D);
const _kAccent = Color(0xFF10A37F);      // ChatGPT green
const _kAccentDim = Color(0xFF0D8A6A);
const _kDanger = Color(0xFFEF4444);
const _kWarn = Color(0xFFF59E0B);
const _kTextPrimary = Color(0xFFECECEC);
const _kTextSecondary = Color(0xFF8E8EA0);
const _kTextMuted = Color(0xFF565869);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ── Controllers ───────────────────────────────────────────────────────────
  final _resumeCtrl = TextEditingController();
  final _jobCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  // ── State ──────────────────────────────────────────────────────────────────
  AnalysisResult? _result;
  bool _isLoading = false;
  String? _error;
  String _activeNav = 'analyzer';

  // ── History (in-memory) ───────────────────────────────────────────────────
  final List<_HistoryItem> _history = [];

  @override
  void dispose() {
    _resumeCtrl.dispose();
    _jobCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  // ── Analyze ────────────────────────────────────────────────────────────────
  Future<void> _analyze() async {
    final resume = _resumeCtrl.text.trim();
    final job = _jobCtrl.text.trim();

    if (resume.isEmpty || job.isEmpty) {
      setState(() => _error = 'Please fill in both the resume and job description fields.');
      return;
    }
    if (resume.length < 50) {
      setState(() => _error = 'Resume text seems too short. Please paste the full resume.');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _result = null;
    });

    try {
      final result = await AIService.analyzeResume(
        resume: resume,
        jobDescription: job,
      );
      setState(() {
        _result = result;
        _history.insert(0, _HistoryItem(
          timestamp: DateTime.now(),
          score: result.matchScore,
          label: result.scoreLabel,
        ));
      });
      // Scroll to results
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
          );
        }
      });
    } on AIServiceException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = 'Unexpected error: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearAll() {
    setState(() {
      _resumeCtrl.clear();
      _jobCtrl.clear();
      _result = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: _kBgBase,
      body: Row(
        children: [
          // ── Sidebar ──────────────────────────────────────────────────────
          if (!isMobile) _buildSidebar(),

          // ── Main Content ─────────────────────────────────────────────────
          Expanded(
            child: Column(
              children: [
                _buildTopBar(isMobile),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollCtrl,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 16 : 48,
                      vertical: 32,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHero(),
                            const SizedBox(height: 32),
                            _buildInputSection(isMobile),
                            const SizedBox(height: 24),
                            _buildAnalyzeButton(),
                            if (_error != null) ...[
                              const SizedBox(height: 20),
                              _buildErrorBanner(),
                            ],
                            if (_isLoading) ...[
                              const SizedBox(height: 40),
                              _buildLoadingState(),
                            ],
                            if (_result != null && !_isLoading) ...[
                              const SizedBox(height: 40),
                              _buildResults(_result!),
                            ],
                            const SizedBox(height: 60),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── SIDEBAR ────────────────────────────────────────────────────────────────
  Widget _buildSidebar() {
    return Container(
      width: 260,
      color: _kSidebar,
      child: Column(
        children: [
          // Brand
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _kAccent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.work_outline_rounded, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                Text(
                  'ResumeAI',
                  style: GoogleFonts.plusJakartaSans(
                    color: _kTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // New Analysis button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: InkWell(
              onTap: _clearAll,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: _kBorder),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add_rounded, color: _kTextSecondary, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      'New Analysis',
                      style: GoogleFonts.plusJakartaSans(
                        color: _kTextSecondary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Nav items
          _navItem(Icons.analytics_outlined, 'Analyzer', 'analyzer'),
          _navItem(Icons.history_rounded, 'History', 'history'),
          _navItem(Icons.tips_and_updates_outlined, 'Tips', 'tips'),

          const Spacer(),

          // History
          if (_history.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'RECENT',
                style: GoogleFonts.plusJakartaSans(
                  color: _kTextMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            ..._history.take(3).map((item) => _historyTile(item)),
          ],

          const SizedBox(height: 16),
          const Divider(color: _kBorder, height: 1),

          // Footer
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: _kAccent.withOpacity(0.2),
                  child: const Icon(Icons.person_outline_rounded, color: _kAccent, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Your Account',
                    style: GoogleFonts.plusJakartaSans(
                      color: _kTextSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                const Icon(Icons.more_horiz, color: _kTextMuted, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, String id) {
    final isActive = _activeNav == id;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: InkWell(
        onTap: () => setState(() => _activeNav = id),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isActive ? _kSurfaceHover : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(icon, color: isActive ? _kTextPrimary : _kTextSecondary, size: 18),
              const SizedBox(width: 12),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: isActive ? _kTextPrimary : _kTextSecondary,
                  fontSize: 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _historyTile(_HistoryItem item) {
    final color = item.score >= 80
        ? _kAccent
        : item.score >= 60
            ? _kWarn
            : _kDanger;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
        child: Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.label,
                    style: GoogleFonts.plusJakartaSans(
                      color: _kTextSecondary,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${item.score}% • ${_formatTime(item.timestamp)}',
                    style: GoogleFonts.plusJakartaSans(
                      color: _kTextMuted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── TOP BAR ────────────────────────────────────────────────────────────────
  Widget _buildTopBar(bool isMobile) {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        color: _kBgBase,
        border: Border(bottom: BorderSide(color: _kBorder, width: 1)),
      ),
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
      child: Row(
        children: [
          if (isMobile) ...[
            const Icon(Icons.menu_rounded, color: _kTextSecondary),
            const SizedBox(width: 16),
          ],
          Text(
            'Resume Job Match Analyzer',
            style: GoogleFonts.plusJakartaSans(
              color: _kTextPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _kAccent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _kAccent.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(color: _kAccent, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text(
                  'Claude Powered',
                  style: GoogleFonts.plusJakartaSans(
                    color: _kAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── HERO ───────────────────────────────────────────────────────────────────
  Widget _buildHero() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_kAccent, Color(0xFF0D8A6A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: _kAccent.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.document_scanner_outlined, color: Colors.white, size: 30),
        ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
        const SizedBox(height: 16),
        Text(
          'How strong is your application?',
          style: GoogleFonts.plusJakartaSans(
            color: _kTextPrimary,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 100.ms, duration: 400.ms).slideY(begin: 0.2, end: 0),
        const SizedBox(height: 8),
        Text(
          'Paste your resume and job description to get an AI-powered match analysis.',
          style: GoogleFonts.plusJakartaSans(
            color: _kTextSecondary,
            fontSize: 14,
            height: 1.6,
          ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
      ],
    );
  }

  // ── INPUT SECTION ──────────────────────────────────────────────────────────
  Widget _buildInputSection(bool isMobile) {
    final inputs = [
      _InputConfig(
        controller: _resumeCtrl,
        label: 'Your Resume',
        hint: 'Paste your full resume here…\n\nInclude work experience, skills, education, and any other relevant information.',
        icon: Icons.person_outline_rounded,
        color: const Color(0xFF6366F1),
      ),
      _InputConfig(
        controller: _jobCtrl,
        label: 'Job Description',
        hint: 'Paste the job posting here…\n\nInclude the full description with requirements, responsibilities, and preferred qualifications.',
        icon: Icons.work_outline_rounded,
        color: _kAccent,
      ),
    ];

    if (isMobile) {
      return Column(
        children: inputs
            .map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildTextField(c),
                ))
            .toList(),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildTextField(inputs[0])),
        const SizedBox(width: 16),
        Expanded(child: _buildTextField(inputs[1])),
      ],
    ).animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildTextField(_InputConfig config) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(config.icon, size: 16, color: config.color),
            const SizedBox(width: 8),
            Text(
              config.label,
              style: GoogleFonts.plusJakartaSans(
                color: _kTextPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: _kSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder),
          ),
          child: TextField(
            controller: config.controller,
            maxLines: 12,
            style: GoogleFonts.sourceCodePro(
              color: _kTextPrimary,
              fontSize: 13,
              height: 1.6,
            ),
            decoration: InputDecoration(
              hintText: config.hint,
              hintStyle: GoogleFonts.plusJakartaSans(
                color: _kTextMuted,
                fontSize: 13,
                height: 1.6,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
            cursorColor: config.color,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
        ),
        const SizedBox(height: 6),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: config.controller,
          builder: (_, value, __) => Text(
            '${value.text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length} words',
            style: GoogleFonts.plusJakartaSans(
              color: _kTextMuted,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  // ── ANALYZE BUTTON ─────────────────────────────────────────────────────────
  Widget _buildAnalyzeButton() {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isLoading ? null : _analyze,
            borderRadius: BorderRadius.circular(12),
            child: Ink(
              decoration: BoxDecoration(
                gradient: _isLoading
                    ? null
                    : const LinearGradient(
                        colors: [_kAccent, Color(0xFF059669)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                color: _isLoading ? _kSurface : null,
                borderRadius: BorderRadius.circular(12),
                boxShadow: _isLoading
                    ? null
                    : [
                        BoxShadow(
                          color: _kAccent.withOpacity(0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isLoading)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: _kTextSecondary,
                        ),
                      )
                    else
                      const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
                    const SizedBox(width: 10),
                    Text(
                      _isLoading ? 'Analyzing…' : 'Analyze Match',
                      style: GoogleFonts.plusJakartaSans(
                        color: _isLoading ? _kTextSecondary : Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── ERROR BANNER ───────────────────────────────────────────────────────────
  Widget _buildErrorBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kDanger.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kDanger.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: _kDanger, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _error!,
              style: GoogleFonts.plusJakartaSans(
                color: _kDanger,
                fontSize: 13,
              ),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _error = null),
            icon: const Icon(Icons.close_rounded, color: _kDanger, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    ).animate().shake(duration: 400.ms);
  }

  // ── LOADING STATE ──────────────────────────────────────────────────────────
  Widget _buildLoadingState() {
    return Column(
      children: [
        const SizedBox(
          width: 48,
          height: 48,
          child: CircularProgressIndicator(
            color: _kAccent,
            strokeWidth: 3,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Analyzing your application…',
          style: GoogleFonts.plusJakartaSans(
            color: _kTextSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Our AI recruiter is comparing your resume against the job requirements.',
          style: GoogleFonts.plusJakartaSans(
            color: _kTextMuted,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        _buildLoadingSteps(),
      ],
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildLoadingSteps() {
    final steps = [
      'Reading resume content…',
      'Parsing job requirements…',
      'Matching skills & experience…',
      'Generating recommendations…',
    ];
    return Column(
      children: steps.asMap().entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: _kAccent.withOpacity(0.6),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                steps[entry.key],
                style: GoogleFonts.plusJakartaSans(
                  color: _kTextMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ).animate(delay: Duration(milliseconds: entry.key * 300)).fadeIn();
      }).toList(),
    );
  }

  // ── RESULTS ────────────────────────────────────────────────────────────────
  Widget _buildResults(AnalysisResult result) {
    return Column(
      children: [
        // Divider
        Row(
          children: [
            const Expanded(child: Divider(color: _kBorder)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Analysis Results',
                style: GoogleFonts.plusJakartaSans(
                  color: _kTextMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const Expanded(child: Divider(color: _kBorder)),
          ],
        ),
        const SizedBox(height: 32),

        // Score card (full width)
        _buildScoreCard(result),
        const SizedBox(height: 20),

        // Three detail cards
        LayoutBuilder(builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          if (isMobile) {
            return Column(
              children: [
                _buildListCard(
                  title: 'Strengths',
                  icon: Icons.check_circle_outline_rounded,
                  color: _kAccent,
                  items: result.strengths,
                  emptyMsg: 'No strengths identified.',
                ),
                const SizedBox(height: 16),
                _buildListCard(
                  title: 'Missing Skills',
                  icon: Icons.cancel_outlined,
                  color: _kDanger,
                  items: result.missingSkills,
                  emptyMsg: 'No missing skills found — great match!',
                ),
                const SizedBox(height: 16),
                _buildListCard(
                  title: 'Suggestions',
                  icon: Icons.tips_and_updates_outlined,
                  color: _kWarn,
                  items: result.suggestions,
                  emptyMsg: 'No suggestions at this time.',
                ),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildListCard(
                  title: 'Strengths',
                  icon: Icons.check_circle_outline_rounded,
                  color: _kAccent,
                  items: result.strengths,
                  emptyMsg: 'No strengths identified.',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildListCard(
                  title: 'Missing Skills',
                  icon: Icons.cancel_outlined,
                  color: _kDanger,
                  items: result.missingSkills,
                  emptyMsg: 'No missing skills — great match!',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildListCard(
                  title: 'Suggestions',
                  icon: Icons.tips_and_updates_outlined,
                  color: _kWarn,
                  items: result.suggestions,
                  emptyMsg: 'No suggestions at this time.',
                ),
              ),
            ],
          );
        }),

        const SizedBox(height: 32),

        // Action row
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildActionChip(
              icon: Icons.copy_rounded,
              label: 'Copy Results',
              onTap: () => _copyResults(result),
            ),
            const SizedBox(width: 12),
            _buildActionChip(
              icon: Icons.refresh_rounded,
              label: 'New Analysis',
              onTap: _clearAll,
            ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.08, end: 0);
  }

  // ── SCORE CARD ─────────────────────────────────────────────────────────────
  Widget _buildScoreCard(AnalysisResult result) {
    final score = result.matchScore;
    final color = score >= 80
        ? _kAccent
        : score >= 60
            ? _kWarn
            : _kDanger;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // Circular progress
          CircularPercentIndicator(
            radius: 60.0,
            lineWidth: 8.0,
            percent: result.scorePercent,
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$score',
                  style: GoogleFonts.plusJakartaSans(
                    color: color,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '%',
                  style: GoogleFonts.plusJakartaSans(
                    color: _kTextMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            progressColor: color,
            backgroundColor: color.withOpacity(0.15),
            circularStrokeCap: CircularStrokeCap.round,
            animation: true,
            animationDuration: 1000,
          ),
          const SizedBox(width: 28),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: color.withOpacity(0.3)),
                      ),
                      child: Text(
                        result.scoreLabel,
                        style: GoogleFonts.plusJakartaSans(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Match Score',
                  style: GoogleFonts.plusJakartaSans(
                    color: _kTextPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _getScoreDescription(score),
                  style: GoogleFonts.plusJakartaSans(
                    color: _kTextSecondary,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: result.scorePercent,
                    backgroundColor: color.withOpacity(0.15),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0', style: GoogleFonts.plusJakartaSans(color: _kTextMuted, fontSize: 10)),
                    Text('50', style: GoogleFonts.plusJakartaSans(color: _kTextMuted, fontSize: 10)),
                    Text('100', style: GoogleFonts.plusJakartaSans(color: _kTextMuted, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── LIST CARD ──────────────────────────────────────────────────────────────
  Widget _buildListCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<String> items,
    required String emptyMsg,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  color: _kTextPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${items.length}',
                  style: GoogleFonts.plusJakartaSans(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Text(
              emptyMsg,
              style: GoogleFonts.plusJakartaSans(
                color: _kTextMuted,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            )
          else
            ...items.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.7),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: GoogleFonts.plusJakartaSans(
                          color: _kTextSecondary,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate(delay: Duration(milliseconds: entry.key * 80)).fadeIn().slideX(begin: -0.05, end: 0);
            }),
        ],
      ),
    );
  }

  // ── ACTION CHIP ────────────────────────────────────────────────────────────
  Widget _buildActionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: _kSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _kBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: _kTextSecondary, size: 16),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: _kTextSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  String _getScoreDescription(int score) {
    if (score >= 80) {
      return 'Your resume closely aligns with this role. You are a strong candidate — apply with confidence.';
    }
    if (score >= 60) {
      return 'Your background is a good fit. Address a few gaps and tailor your resume to improve your chances.';
    }
    if (score >= 40) {
      return 'There is partial alignment. Significant tailoring and skill development is recommended.';
    }
    return 'Your current resume has limited alignment with this role. Consider developing the missing skills.';
  }

  void _copyResults(AnalysisResult result) {
    final buffer = StringBuffer();
    buffer.writeln('=== RESUME MATCH ANALYSIS ===\n');
    buffer.writeln('Match Score: ${result.matchScore}% — ${result.scoreLabel}\n');
    buffer.writeln('STRENGTHS:');
    for (final s in result.strengths) buffer.writeln('• $s');
    buffer.writeln('\nMISSING SKILLS:');
    for (final m in result.missingSkills) buffer.writeln('• $m');
    buffer.writeln('\nSUGGESTIONS:');
    for (final s in result.suggestions) buffer.writeln('• $s');

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Results copied to clipboard!',
            style: GoogleFonts.plusJakartaSans(color: Colors.white),
          ),
          backgroundColor: _kAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${diff.inHours}h ago';
  }
}

// ── Internal models ───────────────────────────────────────────────────────────
class _InputConfig {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final Color color;

  const _InputConfig({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.color,
  });
}

class _HistoryItem {
  final DateTime timestamp;
  final int score;
  final String label;

  const _HistoryItem({
    required this.timestamp,
    required this.score,
    required this.label,
  });
}
