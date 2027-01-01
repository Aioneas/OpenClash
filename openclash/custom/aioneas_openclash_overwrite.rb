# encoding: UTF-8
require 'yaml'

config_file = ARGV[0]
raise 'missing config path' if config_file.nil? || config_file.empty?
raise "config not found: #{config_file}" unless File.exist?(config_file)

value = YAML.load_file(config_file)
value ||= {}

all_proxy_names = Array(value['proxies']).map do |proxy|
  name = proxy.is_a?(Hash) ? proxy['name'] : nil
  name if name.is_a?(String) && !name.empty?
end.compact

region_patterns = {
  'HK' => /(🇭🇰|香港|Hong|HK)/i,
  'US' => /(🇺🇸|美国|States|US)/i,
  'JP' => /(🇯🇵|日本|Japan|JP)/i,
  'TW' => /(🇹🇼|台湾|台灣|Taiwan|TW|🇨🇳 台湾)/i,
  'SG' => /(🇸🇬|新加坡|Singapore|SG)/i,
  'PH' => /(🇵🇭|菲律宾|菲律賓|Philippines|PH)/i
}

region_names = {}
region_patterns.each do |region, pattern|
  nodes = all_proxy_names.select { |name| name =~ pattern }
  nodes = all_proxy_names.dup if nodes.empty?
  nodes = ['DIRECT'] if nodes.empty?
  region_names[region] = nodes.uniq
end

groups = []
groups << {
  'name' => 'Proxies',
  'type' => 'select',
  'proxies' => (['HK', 'JP', 'SG', 'TW', 'US', 'PH'] + all_proxy_names).uniq
}
groups << {'name' => 'Final', 'type' => 'select', 'proxies' => ['Proxies', 'DIRECT']}
groups << {'name' => 'Google', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Apple', 'type' => 'select', 'proxies' => ['Proxies', 'DIRECT', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Apple Intelligence', 'type' => 'select', 'proxies' => ['US', 'Proxies', 'HK', 'JP', 'SG', 'TW']}
groups << {'name' => 'Apple News', 'type' => 'select', 'proxies' => ['US', 'Proxies', 'HK', 'JP', 'SG', 'TW']}
groups << {'name' => 'X', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Muse', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Facebook', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Grok', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Antigravity', 'type' => 'select', 'proxies' => ['HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'OpenAI', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Claude', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'DeepSeek', 'type' => 'select', 'proxies' => ['Proxies', 'DIRECT', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'YouTube', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Netflix', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Disney', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'HBOMax', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Bahamut', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'TW']}
groups << {'name' => 'BiliBili', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'TW']}
groups << {'name' => 'Spotify', 'type' => 'select', 'proxies' => ['PH', 'Proxies', 'DIRECT', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Steam', 'type' => 'select', 'proxies' => ['Proxies', 'DIRECT', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Telegram', 'type' => 'select', 'proxies' => ['Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Microsoft', 'type' => 'select', 'proxies' => ['Proxies', 'DIRECT', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'GitHub', 'type' => 'select', 'proxies' => ['Proxies', 'DIRECT', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'PayPal', 'type' => 'select', 'proxies' => ['Proxies', 'DIRECT', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Link', 'type' => 'select', 'proxies' => ['PayPal', 'Proxies', 'DIRECT', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'WeChat', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'QQ', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '拼多多', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '番茄小说', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '小红书', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '看理想', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '抖音', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '支付宝', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '米家', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '微信读书', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '中国银行', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '中国农业银行', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => '掌上生活', 'type' => 'select', 'proxies' => ['DIRECT', 'HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'WSJ', 'type' => 'select', 'proxies' => ['HK', 'Proxies', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'Economist', 'type' => 'select', 'proxies' => ['SG', 'Proxies', 'HK', 'JP', 'TW', 'US', 'DIRECT']}
groups << {'name' => 'NewYorkTimes', 'type' => 'select', 'proxies' => ['SG', 'Proxies', 'HK', 'JP', 'TW', 'US', 'DIRECT']}
groups << {'name' => 'Caixin', 'type' => 'select', 'proxies' => ['SG', 'Proxies', 'HK', 'JP', 'TW', 'US', 'DIRECT']}
groups << {'name' => 'Speedtest', 'type' => 'select', 'proxies' => ['DIRECT', 'Proxies', 'HK', 'JP', 'SG', 'TW', 'US']}
groups << {'name' => 'BlockiOSUpdate', 'type' => 'select', 'proxies' => ['REJECT', 'DIRECT']}
%w[HK JP SG TW US PH].each do |region|
  groups << {'name' => region, 'type' => 'select', 'proxies' => region_names[region]}
end
group_icons = {
  "Proxies" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Global.png",
  "Final" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Final.png",
  "Google" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Google.png",
  "Apple" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Apple.png",
  "BlockiOSUpdate" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/BlockiOSUpdate.png",
  "Apple Intelligence" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/AppleIntelligence.png?v=siri-ai",
  "Apple News" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Apple_News.png",
  "X" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/X.png",
  "Muse" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/Muse.png",
  "Facebook" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/Facebook.png",
  "Grok" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Grok.png",
  "Antigravity" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Antigravity.png",
  "OpenAI" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/ChatGPT.png",
  "Claude" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/claude.png",
  "DeepSeek" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/DeepSeek.png?v=20260428a",
  "YouTube" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/YouTube.png",
  "Netflix" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Netflix.png",
  "Disney" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Disney.png",
  "HBOMax" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/HBO.png",
  "Bahamut" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Bahamut.png",
  "BiliBili" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/bilibili_3.png",
  "Spotify" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Spotify.png",
  "Steam" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Steam.png",
  "Telegram" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Telegram.png",
  "Microsoft" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/Microsoft.png",
  "GitHub" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/GitHub.png",
  "PayPal" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/PayPal.png",
  "Link" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/Link.png",
  "WeChat" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/WeChat_AppStore.png?v=20260516f",
  "QQ" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/QQ.png",
  "拼多多" => "https://raw.githubusercontent.com/Aioneas/Surge/refs/heads/main/Icon/Pinduoduo.png?v=glyph2",
  "番茄小说" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/Fanqie.png",
  "小红书" => "https://raw.githubusercontent.com/Aioneas/Surge/refs/heads/main/Icon/Xiaohongshu.png?v=glyph2",
  "看理想" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/Vistopia.png",
  "抖音" => "https://raw.githubusercontent.com/Aioneas/Surge/refs/heads/main/Icon/Douyin.png?v=glyph2",
  "支付宝" => "https://raw.githubusercontent.com/Aioneas/Surge/refs/heads/main/Icon/Alipay.png?v=glyph2",
  "米家" => "https://raw.githubusercontent.com/Aioneas/Surge/refs/heads/main/Icon/MiHome.png?v=glyph2",
  "微信读书" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/WeRead.png",
  "中国银行" => "https://raw.githubusercontent.com/Aioneas/Surge/refs/heads/main/Icon/BOC.png?v=glyph2",
  "中国农业银行" => "https://raw.githubusercontent.com/Aioneas/Surge/refs/heads/main/Icon/ABCChina.png?v=glyph2",
  "掌上生活" => "https://raw.githubusercontent.com/Aioneas/Surge/refs/heads/main/Icon/CMBLife.png?v=glyph2",
  "WSJ" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/WSJ_AppStore.png?v=20260516f",
  "Economist" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/Economist.png",
  "NewYorkTimes" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/NewYorkTimes.png",
  "Caixin" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/Caixin.png",
  "Speedtest" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Speedtest.png",
  "HK" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Hong_Kong.png",
  "US" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/United_States.png",
  "JP" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Japan.png",
  "TW" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Taiwan.png",
  "SG" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Singapore.png",
  "PH" => "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Philippines.png",
}
groups.each { |group| group['icon'] = group_icons.fetch(group['name']) }

value['proxy-groups'] = groups

openclash_cn_provider = value.dig('rule-providers', 'oc-cn-domain')

value['rule-providers'] = {
  'YouTube' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/YouTube.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/youtube.clash.yaml','interval'=>86400},
  'Disney' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Disney.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/disney.clash.yaml','interval'=>86400},
  'HBOMax' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/HBOMax.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/hbomax.clash.yaml','interval'=>86400},
  'Netflix' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Netflix.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/netflix.clash.yaml','interval'=>86400},
  'Bahamut' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Bahamut.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/bahamut.clash.yaml','interval'=>86400},
  'BiliBili' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/BiliBili.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/bilibili.clash.yaml','interval'=>86400},
  'Spotify' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Spotify.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/spotify.clash.yaml','interval'=>86400},
  'Steam' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Steam.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/steam.clash.yaml','interval'=>86400},
  'Telegram' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Telegram.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/telegram.clash.yaml','interval'=>86400},
  'Google' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Google.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/google.clash.yaml','interval'=>86400},
  'Microsoft' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Microsoft.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/microsoft.clash.yaml','interval'=>86400},
  'GitHub' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/GitHub.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/github.clash.yaml','interval'=>86400},
  'X' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/X.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/x.clash.yaml','interval'=>86400},
  'Muse' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/Muse.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/muse.list','interval'=>86400},
  'Facebook' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/Facebook.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/facebook.list','interval'=>86400},
  'Grok' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Grok.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/grok-service.clash.yaml','interval'=>86400},
  'Antigravity' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Antigravity.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/antigravity.clash.yaml','interval'=>86400},
  'OpenAI' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/OpenAI.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/openai.clash.yaml','interval'=>86400},
  'Claude' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Claude.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/claude.clash.yaml','interval'=>86400},
  'DeepSeek' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/DeepSeek.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/deepseek.clash.yaml','interval'=>86400},
  'PayPal' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/PayPal.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/paypal.clash.yaml','interval'=>86400},
  'Link' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Link.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/link.clash.yaml','interval'=>86400},
  'WeChat' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/WeChat.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/wechat.clash.yaml','interval'=>86400},
  'QQ' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/QQ.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/qq.list','interval'=>86400},
  'Pinduoduo' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/Pinduoduo.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/pinduoduo.list','interval'=>86400},
  'Fanqie' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/Fanqie.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/fanqie.list','interval'=>86400},
  'Xiaohongshu' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/Xiaohongshu.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/xiaohongshu.list','interval'=>86400},
  'Vistopia' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/Vistopia.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/vistopia.list','interval'=>86400},
  'Douyin' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/Douyin.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/douyin.list','interval'=>86400},
  'Alipay' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/Alipay.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/alipay.list','interval'=>86400},
  'MiHome' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/MiHome.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/mihome.list','interval'=>86400},
  'WeRead' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/WeRead.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/weread.list','interval'=>86400},
  'BOC' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/BOC.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/boc.list','interval'=>86400},
  'ABCChina' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/ABCChina.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/abchina.list','interval'=>86400},
  'CMBLife' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/CMBLife.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/cmblife.list','interval'=>86400},
  'WSJ' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/WSJ.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/wsj.clash.yaml','interval'=>86400},
  'Economist' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Economist.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/economist.clash.yaml','interval'=>86400},
  'NewYorkTimes' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/NewYorkTimes.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/newyorktimes.clash.yaml','interval'=>86400},
  'Caixin' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Caixin.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/caixin.clash.yaml','interval'=>86400},
  'Apple' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Apple.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/apple.clash.yaml','interval'=>86400},
  'BlockiOSUpdate' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/BlockiOSUpdate.list','url'=>'https://raw.githubusercontent.com/ddgksf2013/Filter/refs/heads/master/BlockiOSUpdate.list','interval'=>86400},
  'AppleIntelligence' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/AppleIntelligence.list','url'=>'https://raw.githubusercontent.com/ddgksf2013/Filter/refs/heads/master/AppleIntelligence.list','interval'=>86400},
  'AppleNews' => {'type'=>'http','behavior'=>'classical','format'=>'text','path'=>'./rule_provider/AppleNews.list','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/apple-news-ios.list','interval'=>86400},
  'Speedtest' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Speedtest.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/speedtest.clash.yaml','interval'=>86400},
  'Global' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Global.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/global.clash.yaml','interval'=>86400},
  'Pixiv' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Pixiv.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/pixiv.clash.yaml','interval'=>86400},
  'ChinaDomain' => {'type'=>'http','behavior'=>'domain','format'=>'mrs','path'=>'./rule_provider/ChinaDomain.mrs','url'=>'https://cdn.jsdelivr.net/gh/DustinWin/ruleset_geodata@mihomo-ruleset/cn.mrs','interval'=>86400},
  'ChinaIP' => {'type'=>'http','behavior'=>'ipcidr','format'=>'mrs','path'=>'./rule_provider/ChinaIP.mrs','url'=>'https://cdn.jsdelivr.net/gh/DustinWin/ruleset_geodata@mihomo-ruleset/cnip.mrs','interval'=>86400},
  'Lan' => {'type'=>'http','behavior'=>'classical','path'=>'./rule_provider/Lan.yaml','url'=>'https://raw.githubusercontent.com/Aioneas/Surge/main/List/lan.clash.yaml','interval'=>86400}
}

value['rule-providers']['oc-cn-domain'] = openclash_cn_provider if openclash_cn_provider

custom_rule_file = '/etc/openclash/custom/openclash_custom_rules.list'
if File.exist?(custom_rule_file)
  custom_data = YAML.load_file(custom_rule_file)
  if custom_data.is_a?(Hash) && custom_data['rules'].is_a?(Array)
    value['rules'] = custom_data['rules']
  end
end

value['mode'] = 'rule'
value['log-level'] ||= 'info'
value['ipv6'] = false if value.key?('ipv6')

File.open(config_file, 'w') { |f| YAML.dump(value, f) }
puts "#{Time.now.strftime('%F %T')} Info: Aioneas OpenClash overwrite applied successfully."
