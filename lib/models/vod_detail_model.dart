/// CMS 分类（Tab）：type_id + type_name
class CmsCategory {
  final String typeId;
  final String typeName;

  const CmsCategory({
    required this.typeId,
    required this.typeName,
  });

  factory CmsCategory.fromJson(dynamic json) {
    if (json is Map) {
      final m = Map<String, dynamic>.from(json);
      return CmsCategory(
        typeId: (m['type_id'] ?? m['id']).toString(),
        typeName: (m['type_name'] ?? m['name']).toString(),
      );
    }
    if (json is String) {
      return CmsCategory(typeId: json, typeName: json);
    }
    return const CmsCategory(typeId: '', typeName: '');
  }

  Map<String, dynamic> toJson() => {
        'type_id': typeId,
        'type_name': typeName,
      };
}

/// CMS 采集接口通用响应（对应 TVBox AbsJson）
/// 接口：GET {api}?ac=detail&ids={vodId}
class CmsVodDetailResponse {
  final int code;
  final int page;
  final int pagecount;
  final int total;
  final String msg;
  final List<CmsCategory> classList;
  final List<CmsVodDetail> list;

  const CmsVodDetailResponse({
    this.code = 0,
    this.page = 1,
    this.pagecount = 0,
    this.total = 0,
    this.msg = '',
    this.classList = const [],
    this.list = const [],
  });

  bool get success => code == 1;

  CmsVodDetail? get firstOrNull => list.isEmpty ? null : list.first;

  factory CmsVodDetailResponse.fromJson(Map<String, dynamic> json) {
    final rawList = (json['list'] as List?) ?? [];
    final rawClass = (json['class'] as List?) ?? [];
    return CmsVodDetailResponse(
      code: (json['code'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pagecount: (json['pagecount'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      msg: (json['msg'] as String?) ?? '',
      classList: rawClass.map((e) => CmsCategory.fromJson(e)).where((c) => c.typeName.isNotEmpty).toList(),
      list: rawList
          .map((e) => CmsVodDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'code': code,
        'page': page,
        'pagecount': pagecount,
        'total': total,
        'msg': msg,
        'class': classList.map((e) => e.toJson()).toList(),
        'list': list.map((e) => e.toJson()).toList(),
      };
}

/// 首页聚合响应：分类 + 影片列表 + 分页信息
class HomeListResponse {
  final List<CmsCategory> categories;
  final List<CmsVodDetail> list;
  final int page;
  final int pagecount;
  final int total;

  const HomeListResponse({
    required this.categories,
    required this.list,
    required this.page,
    required this.pagecount,
    required this.total,
  });
}

/// CMS 单个影片详情（对应 TVBox AbsJsonVod）
/// 关键：vod_play_from 与 vod_play_url 用 $$$ 拆分成多条播放线路
class CmsVodDetail {
  final String vodId;
  final String vodName;
  final String typeName;
  final String vodPic;
  final String vodArea;
  final String vodLang;
  final String vodYear;
  final String vodActor;
  final String vodDirector;
  final String vodContent;
  final String vodRemarks;
  final String vodScore;

  /// 原始线路名集合（$$$ 切分前）
  final String rawPlayFrom;

  /// 原始线路 URL 集合（$$$ 切分前，内部 #/$ 切分剧集）
  final String rawPlayUrl;

  const CmsVodDetail({
    this.vodId = '',
    this.vodName = '',
    this.typeName = '',
    this.vodPic = '',
    this.vodArea = '',
    this.vodLang = '',
    this.vodYear = '',
    this.vodActor = '',
    this.vodDirector = '',
    this.vodContent = '',
    this.vodRemarks = '',
    this.vodScore = '',
    this.rawPlayFrom = '',
    this.rawPlayUrl = '',
  });

  /// 解析成：线路名 -> 剧集列表（倒序/正序按 TVBox 默认策略）
  List<VodPlayLine> getPlayLines() {
    if (rawPlayFrom.isEmpty || rawPlayUrl.isEmpty) return const [];
    final flags = rawPlayFrom.split('___').expand((s) => s.split('\$\$\$'));
    final urls = rawPlayUrl.split('___').expand((s) => s.split('\$\$\$'));
    final flagList = flags.where((e) => e.trim().isNotEmpty).toList();
    final urlList = urls.where((e) => e.trim().isNotEmpty).toList();
    final List<VodPlayLine> lines = [];
    for (int i = 0; i < flagList.length && i < urlList.length; i++) {
      lines.add(VodPlayLine.parse(flagList[i].trim(), urlList[i].trim()));
    }
    // 少于等于 5 条线路时，集数倒序检查（对应 TVBox）
    if (lines.length <= 5) {
      for (int i = 0; i < lines.length; i++) {
        if (_shouldReverse(lines[i].episodes)) {
          lines[i] = lines[i].copyWith(
              episodes: List<VodEpisode>.from(lines[i].episodes.reversed));
        }
      }
    }
    return lines;
  }

  bool _shouldReverse(List<VodEpisode> list) {
    int asc = 0, desc = 0;
    int limit = (list.length - 1).clamp(0, 6);
    for (int i = 0; i < limit; i++) {
      final curr = _extractNumber(list[i].name);
      final next = _extractNumber(list[i + 1].name);
      if (curr < next) {
        asc++;
        if (asc == 2) return false;
      } else if (curr > next) {
        desc++;
        if (desc == 2) return true;
      }
    }
    return false;
  }

  int _extractNumber(String name) {
    final m = RegExp(r'\d+').firstMatch(name);
    return m == null ? 0 : int.tryParse(m.group(0)!) ?? 0;
  }

  factory CmsVodDetail.fromJson(Map<String, dynamic> json) {
    final rawId = json['vod_id'];
    return CmsVodDetail(
      vodId: rawId == null ? '' : rawId.toString(),
      vodName: (json['vod_name'] as String?) ?? '',
      typeName: (json['type_name'] as String?) ?? '',
      vodPic: (json['vod_pic'] as String?) ?? '',
      vodArea: (json['vod_area'] as String?) ?? '',
      vodLang: (json['vod_lang'] as String?) ?? '',
      vodYear: (json['vod_year'] as String?) ?? '',
      vodActor: (json['vod_actor'] as String?) ?? '',
      vodDirector: (json['vod_director'] as String?) ?? '',
      vodContent: (json['vod_content'] as String?) ?? '',
      vodRemarks: (json['vod_remarks'] as String?) ?? '',
      vodScore: (json['vod_score'] as String?) ?? '',
      rawPlayFrom: (json['vod_play_from'] as String?) ?? '',
      rawPlayUrl: (json['vod_play_url'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'vod_id': vodId,
        'vod_name': vodName,
        'type_name': typeName,
        'vod_pic': vodPic,
        'vod_area': vodArea,
        'vod_lang': vodLang,
        'vod_year': vodYear,
        'vod_actor': vodActor,
        'vod_director': vodDirector,
        'vod_content': vodContent,
        'vod_remarks': vodRemarks,
        'vod_score': vodScore,
        'vod_play_from': rawPlayFrom,
        'vod_play_url': rawPlayUrl,
      };
}

/// 一条播放线路（例如“腾讯视频 m3u8”）
class VodPlayLine {
  final String name;
  final List<VodEpisode> episodes;

  const VodPlayLine({required this.name, required this.episodes});

  VodPlayLine copyWith({String? name, List<VodEpisode>? episodes}) {
    return VodPlayLine(
      name: name ?? this.name,
      episodes: episodes ?? this.episodes,
    );
  }

  /// 解析 "第01集$http://xxx/index.m3u8#第02集$http://..."
  factory VodPlayLine.parse(String flag, String rawUrls) {
    final episodeStrs = rawUrls
        .split('#')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);
    final List<VodEpisode> list = [];
    for (final s in episodeStrs) {
      final idx = s.indexOf('\$');
      if (idx < 0) continue;
      final n = s.substring(0, idx).trim();
      final u = s.substring(idx + 1).trim();
      if (n.isEmpty || u.isEmpty) continue;
      list.add(VodEpisode(name: n, url: u));
    }
    return VodPlayLine(name: flag, episodes: list);
  }
}

/// 单集：名称 + 原始 URL
class VodEpisode {
  final String name;
  final String url;
  const VodEpisode({required this.name, required this.url});
}

/// 解析源结果：解析 URL + 说明 + 是否真的解析成功
///
/// [resolved] = true ：经过某个 parse 源成功得到新 URL
/// [resolved] = false：所有解析源失败，[playableUrl] 通常就是原始 episodeUrl
class ParseUrlResult {
  final String playableUrl;
  final String message;
  final bool resolved;
  const ParseUrlResult({
    required this.playableUrl,
    this.message = '',
    this.resolved = false,
  });
}
