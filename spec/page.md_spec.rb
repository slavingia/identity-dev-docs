require 'spec_helper'
require 'yaml'

def redirect_page?(path)
  File.read(path).include?('<meta http-equiv="refresh"')
end

RSpec.describe 'all pages' do
  official_banner_enabled = YAML.load_file('_config.yml')['official_banner_enabled']
  files = Dir.glob('_site/**/*.html')
  files.reject! {|path| redirect_page?(path) }
  files.each do |page|
    describe page do
      let(:doc) { Nokogiri::HTML(File.new(page.to_s)) }

      it 'does not have broken Markdown links' do
        expect(doc.to_s).to_not include(')]')
      end

      it 'links to valid headings' do
        expect(doc).to link_to_valid_headers
      end

      unless official_banner_enabled
        it 'leaves out the official government banner' do
          expect(doc.at_css('.usa-banner')).to be_nil
        end
      end

      it 'includes analytics tags' do
        expect(doc.to_s).to include('https://dap.digitalgov.gov')
        expect(doc.to_s).to include('https://www.googletagmanager.com/gtag/js')
      end

      it 'does not include markdown markup in description meta tags', aggregate_failures: true do
        description = doc.at_css('meta[name=description]')
        expect(description[:content]).to_not(include('](')) if description

        og_description = doc.at_css('meta[property="og:description"]')
        expect(og_description[:content]).to_not(include('](')) if og_description
      end
    end
  end
end

RSpec.describe 'official government banner' do
  it 'shows on the home page when official_banner_enabled is on' do
    skip 'official_banner_enabled is off' unless YAML.load_file('_config.yml')['official_banner_enabled']

    doc = Nokogiri::HTML(File.new('_site/index.html'))
    expect(doc.at_css('.usa-banner')).to_not be_nil
  end
end
