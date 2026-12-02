RSpec.describe 'Football blocking signal' do
  records = (1..11).map { |n| { type: 1, data: "192.0.2.#{n}" } }
  cases = {
    'DNS error' => [{ Status: 2 }, '?', nil],
    'truncated response' => [{ Status: 0, TC: true, Answer: records }, '?', nil],
    'empty success' => [{ Status: 0 }, 'NO', 0],
    'below the threshold' => [{ Status: 0, Answer: records.take(2) }, 'NO', 2],
    'at the threshold' => [{ Status: 0, Answer: records.take(10) + [records.first, { type: 5, data: 'alias.example.' }] }, 'NO', 10],
    'above the threshold' => [{ Status: 0, Answer: records }, 'SÍ', 11]
  }

  cases.each do |name, (data, answer, count)|
    %w[full half_horizontal half_vertical quadrant].each do |view|
      it "shows #{name} in #{view}" do
        screen = trmnl.render(view: view, data: data, custom_fields: { language: 'Spanish' })
        expect(screen.find('.laliga-answer').text).to eq(answer)
        if count.nil?
          expect(screen.find('.instance').text).to eq('Sin datos')
          expect(screen).to have_no_text('IPs bloqueadas')
        else
          expect(screen).to have_text("#{count} IPs bloqueadas")
        end
      end
    end
  end
end
