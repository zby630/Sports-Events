import * as echarts from 'echarts'

echarts.registerTheme('campus', {
  color: ['#168578', '#6b99bb', '#e0b56a', '#8f85b7', '#71bfa7', '#cf7f7e', '#a2b3be'],
  textStyle: { fontFamily: 'Segoe UI, Microsoft YaHei, sans-serif', color: '#6c7f87' },
  title: { textStyle: { color: '#243b48' } },
  legend: { icon: 'circle', itemWidth: 8, itemHeight: 8, itemGap: 16, textStyle: { color: '#6c7f87', fontSize: 12 } },
  tooltip: { backgroundColor: '#fff', borderColor: '#e3ebeb', borderWidth: 1, padding: 12, textStyle: { color: '#243b48', fontSize: 12 }, extraCssText: 'border-radius:10px;box-shadow:0 8px 28px rgba(24,55,61,.1);', confine: true },
  categoryAxis: { axisLine: { lineStyle: { color: '#e5eded' } }, axisTick: { show: false }, axisLabel: { color: '#7c8c95' }, splitLine: { show: false } },
  valueAxis: { axisLine: { show: false }, axisTick: { show: false }, axisLabel: { color: '#7c8c95' }, splitLine: { lineStyle: { color: '#edf2f2', type: 'dashed' } } },
  bar: { barMaxWidth: 18, itemStyle: { borderRadius: [0, 5, 5, 0] } },
  line: { symbolSize: 6, lineStyle: { width: 3 } },
  pie: { itemStyle: { borderColor: '#fff', borderWidth: 4, borderRadius: 5 }, label: { color: '#6c7f87', fontSize: 12 }, labelLine: { lineStyle: { color: '#cad8d9' } } }
})
