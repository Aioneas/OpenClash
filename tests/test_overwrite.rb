require 'yaml'
require 'tmpdir'
require 'rbconfig'
require 'open3'

root = File.expand_path('..', __dir__)
overwrite = File.join(root, 'openclash/custom/aioneas_openclash_overwrite.rb')
rules_path = File.join(root, 'openclash/custom/openclash_custom_rules.list')
source = {
  'proxies' => [{'name' => '日本 Example', 'type' => 'ss', 'server' => '127.0.0.1', 'port' => 443, 'cipher' => 'aes-128-gcm', 'password' => 'example-only'}],
  'proxy-providers' => {'sample' => {'type' => 'http', 'url' => 'https://example.com/subscription', 'path' => './proxy_provider/example.yaml'}},
  'dns' => {'enable' => true}, 'ipv6' => false
}
Dir.mktmpdir('openclash-test-') do |dir|
  path = File.join(dir, 'config.yaml')
  File.write(path, YAML.dump(source))
  test_overwrite = File.join(dir, 'overwrite.rb')
  content = File.read(overwrite).sub("'/etc/openclash/custom/openclash_custom_rules.list'", rules_path.inspect)
  raise 'cannot isolate custom rules path' if content == File.read(overwrite)
  File.write(test_overwrite, content)
  stdout, stderr, status = Open3.capture3(RbConfig.ruby, test_overwrite, path)
  raise "overwrite failed: #{stderr}" unless status.success?
  c = YAML.load_file(path)
  raise 'node definitions changed' unless c['proxies'] == source['proxies']
  raise 'subscription definitions changed' unless c['proxy-providers'] == source['proxy-providers']
  raise 'DNS or IPv6 changed' unless c['dns'] == source['dns'] && c['ipv6'] == false
  raise 'unexpected oc-cn-domain provider' if c.fetch('rule-providers').key?('oc-cn-domain')
  groups = c.fetch('proxy-groups').to_h { |g| [g.fetch('name'), g] }
  reference = YAML.load_file(File.join(root, 'public/openclash.public.reference.yaml')).fetch('proxy-groups')
  raise 'reference group order differs from generated config' unless reference.map { |g| g['name'] } == groups.keys
  reference.each do |group|
    name = group['name']
    next if %w[Proxies HK JP SG TW US PH].include?(name)
    raise "reference group differs: #{name}" unless group == groups.fetch(name)
  end
  raise 'some groups lack icons' unless groups.values.all? { |g| g['icon'].to_s.match?(%r{\Ahttps://raw\.githubusercontent\.com/Aioneas/Surge/(?:refs/heads/)?main/Icon/}) }
  %w[X Grok].each do |name|
    raise "#{name} group missing" unless groups[name] && groups[name]['proxies'] == %w[Proxies HK JP SG TW US]
    provider = c.fetch('rule-providers').fetch(name)
    raise "#{name} provider is invalid" unless provider['type'] == 'http' && provider['behavior'] == 'classical' && provider['url'].end_with?('.clash.yaml')
  end
  rules = YAML.load_file(rules_path).fetch('rules')
  direct_apps = {
    'QQ' => ['QQ', 'qq'],
    'Pinduoduo' => ['拼多多', 'pinduoduo'],
    'Fanqie' => ['番茄小说', 'fanqie'],
    'Xiaohongshu' => ['小红书', 'xiaohongshu'],
    'Vistopia' => ['看理想', 'vistopia'],
    'Douyin' => ['抖音', 'douyin'],
    'Alipay' => ['支付宝', 'alipay'],
    'MiHome' => ['米家', 'mihome'],
    'WeRead' => ['微信读书', 'weread'],
    'BOC' => ['中国银行', 'boc'],
    'ABCChina' => ['中国农业银行', 'abchina'],
    'CMBLife' => ['掌上生活', 'cmblife'],
  }
  direct_apps.each do |name, (label, slug)|
    group = groups.fetch(label)
    raise "invalid #{name} policy" unless group['type'] == 'select' && group['proxies'].first == 'DIRECT'
    expected_icon = if %w[QQ Fanqie Vistopia WeRead].include?(name)
      "https://raw.githubusercontent.com/Aioneas/Surge/main/Icon/Rounded2027/#{name}.png"
    else
      "https://raw.githubusercontent.com/Aioneas/Surge/refs/heads/main/Icon/#{name}.png?v=glyph2"
    end
    raise "invalid #{name} icon" unless group['icon'] == expected_icon
    provider = c.fetch('rule-providers').fetch(name)
    raise "invalid #{name} provider" unless provider.values_at('type', 'behavior', 'format', 'url', 'interval') ==
      ['http', 'classical', 'text', "https://raw.githubusercontent.com/Aioneas/Surge/main/List/#{slug}.list", 86400]
    rule = "RULE-SET,#{name},#{label},no-resolve"
    raise "invalid #{name} priority" unless rules.count(rule) == 1 && rules.index(rule) < rules.index('RULE-SET,Global,Proxies')
  end
  raise 'WeRead must precede QQ' unless rules.index('RULE-SET,WeRead,微信读书,no-resolve') < rules.index('RULE-SET,QQ,QQ,no-resolve')
  %w[Muse Facebook].each do |name|
    raise "invalid #{name} selector" unless groups.fetch(name)['proxies'] == %w[Proxies HK JP SG TW US]
    provider = c.fetch('rule-providers').fetch(name)
    raise "invalid #{name} provider" unless provider.values_at('type', 'behavior', 'format', 'url') ==
      ['http', 'classical', 'text', "https://raw.githubusercontent.com/Aioneas/Surge/main/List/#{name.downcase}.list"]
  end
  raise 'Muse must precede shared Meta domains and Global' unless
    rules.index('RULE-SET,Muse,Muse') < rules.index('RULE-SET,Facebook,Facebook') &&
    rules.index('RULE-SET,Facebook,Facebook') < rules.index('RULE-SET,Global,Proxies')
  antigravity = groups.fetch('Antigravity')
  raise 'invalid Antigravity policy' unless antigravity['type'] == 'select' &&
    antigravity['proxies'] == %w[HK Proxies JP SG TW US] && antigravity['icon'].end_with?('/Antigravity.png')
  raise 'invalid Antigravity provider' unless c.fetch('rule-providers').fetch('Antigravity').values_at('type', 'behavior', 'url') ==
    ['http', 'classical', 'https://raw.githubusercontent.com/Aioneas/Surge/main/List/antigravity.clash.yaml']
  update = groups.fetch('BlockiOSUpdate')
  raise 'invalid update selector' unless update['type'] == 'select' && update['proxies'] == %w[REJECT DIRECT]
  raise 'update selector must follow business groups' unless groups.keys.last(7) == %w[BlockiOSUpdate HK JP SG TW US PH]
  raise 'Apple Intelligence must default to US' unless groups.fetch('Apple Intelligence')['proxies'] == %w[US Proxies HK JP SG TW]
  raise 'Apple News must default to US' unless groups.fetch('Apple News')['proxies'] == %w[US Proxies HK JP SG TW]
  raise 'invalid Apple News provider' unless c.fetch('rule-providers').fetch('AppleNews').values_at('format', 'url') ==
    ['text', 'https://raw.githubusercontent.com/Aioneas/Surge/main/List/apple-news-ios.list']
  %w[BlockiOSUpdate AppleIntelligence].each do |service|
    provider = c.fetch('rule-providers').fetch(service)
    raise "invalid #{service} remote provider" unless provider.values_at('type', 'behavior', 'format', 'url') ==
      ['http', 'classical', 'text', "https://raw.githubusercontent.com/ddgksf2013/Filter/refs/heads/master/#{service}.list"]
  end
  raise 'service rules must precede generic providers' unless rules[0, 6] ==
    ['RULE-SET,BlockiOSUpdate,BlockiOSUpdate', 'RULE-SET,AppleIntelligence,Apple Intelligence',
      'RULE-SET,AppleNews,Apple News', 'RULE-SET,Antigravity,Antigravity', 'RULE-SET,Grok,Grok', 'RULE-SET,X,X']
  raise 'mainland rules must follow services and precede Final' unless rules.last(5) ==
    ['RULE-SET,Lan,DIRECT', 'RULE-SET,ChinaDomain,DIRECT', 'RULE-SET,ChinaIP,DIRECT,no-resolve',
     'GEOIP,CN,DIRECT,no-resolve', 'MATCH,Final']
  {'ChinaDomain' => ['domain', 'cn.mrs'], 'ChinaIP' => ['ipcidr', 'cnip.mrs']}.each do |name, (kind, file)|
    provider = c.fetch('rule-providers').fetch(name)
    raise "invalid mainland provider #{name}" unless provider.values_at('type', 'behavior', 'format', 'interval') ==
      ['http', kind, 'mrs', 86400] && provider.fetch('url').end_with?("/#{file}")
  end
  raise 'final rule changed' unless rules.last == 'MATCH,Final'
  raise 'overwrite did not apply rules' unless c['rules'] == rules
  rules.grep(/^RULE-SET,/).each do |rule|
    _, provider, target = rule.split(',')
    raise "missing provider #{provider}" unless c.fetch('rule-providers').key?(provider)
    raise "missing target #{target}" unless groups.key?(target) || target == 'DIRECT'
  end
  cn_provider = {
    'type' => 'http', 'interval' => 43_200, 'behavior' => 'domain', 'format' => 'mrs',
    'url' => 'https://example.com/cn.mrs', 'path' => './rule_provider/oc-cn-domain.mrs'
  }
  dns_with_cn_filter = {'enable' => true, 'fake-ip-filter' => ['geosite:cn', 'rule-set:oc-cn-domain']}
  with_cn_provider = source.merge(
    'dns' => dns_with_cn_filter,
    'rule-providers' => {'oc-cn-domain' => cn_provider, 'unrelated-old-provider' => {'type' => 'file'}}
  )
  File.write(path, YAML.dump(with_cn_provider))
  2.times do
    _, stderr, status = Open3.capture3(RbConfig.ruby, test_overwrite, path)
    raise "overwrite with OpenClash DNS provider failed: #{stderr}" unless status.success?
    result = YAML.load_file(path)
    raise 'OpenClash DNS filter changed' unless result['dns'] == dns_with_cn_filter
    raise 'OpenClash DNS provider changed or missing' unless result.fetch('rule-providers')['oc-cn-domain'] == cn_provider
    raise 'unrelated old provider unexpectedly retained' if result.fetch('rule-providers').key?('unrelated-old-provider')
  end
  puts "OK: #{groups.size} groups, icons, rule priority, subscription and DNS preservation"
end
