import 'package:http/http.dart' as http;

class M3uEntry {
  final String title;
  final String url;
  final String? group;
  final String? logo;
  M3uEntry({required this.title, required this.url, this.group, this.logo});
}

// Very small, permissive M3U parser. Covers common EXTINF tags.
class M3uParser {
  static Future<List<M3uEntry>> fromUrl(String url) async {
    final res = await http.get(Uri.parse(url));
    if(res.statusCode!=200) throw 'HTTP \$res.statusCode';
    return parse(res.body);
  }

  static List<M3uEntry> parse(String content){
    final lines = content.split(RegExp(r'\r?\n'));
    List<M3uEntry> out = [];
    String? currentTitle;
    String? currentGroup;
    String? currentLogo;
    for(var line in lines){
      line = line.trim();
      if(line.isEmpty) continue;
      if(line.startsWith('#EXTINF:')){
        final meta = line.substring(8);
        final lg = RegExp(r'tvg-logo="([^"]+)"').firstMatch(meta)?.group(1);
        final grp = RegExp(r'group-title="([^"]+)"').firstMatch(meta)?.group(1);
        final parts = meta.split(',');
        final title = parts.length>1 ? parts.sublist(1).join(',').trim() : meta;
        currentTitle = title;
        currentGroup = grp;
        currentLogo = lg;
      } else if(!line.startsWith('#')){
        if(currentTitle==null) currentTitle = line;
        out.add(M3uEntry(title: currentTitle, url: line, group: currentGroup, logo: currentLogo));
        currentTitle=null; currentGroup=null; currentLogo=null;
      }
    }
    return out;
  }
}
