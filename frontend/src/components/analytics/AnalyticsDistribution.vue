<template>
  <div class="analytics-distribution" :class="{ 'analytics-distribution-filled': hasData }" v-loading="busy" :aria-busy="busy">
    <div class="analytics-donut">
      <AnalyticsChart :option="option" :busy="busy && !hasData"
        :empty-text="hasData ? '当前分类已全部隐藏' : emptyText" />
      <div v-if="option" class="analytics-donut-total" aria-hidden="true">
        <strong>{{ formatter.format(visibleTotal) }}</strong>
        <span>{{ totalLabel }}</span>
      </div>
    </div>
    <ul v-if="hasData" class="analytics-legend" :aria-label="totalLabel + '分类'">
      <li v-for="row in coloredRows" :key="row.name">
        <button type="button" :aria-pressed="!hidden.includes(row.name)" @click="toggle(row.name)">
          <span class="analytics-legend-dot" :style="{ backgroundColor: row.color }" aria-hidden="true"></span>
          <span class="analytics-legend-name">{{ row.name }}</span>
          <strong>{{ formatter.format(row.value) }}</strong>
        </button>
      </li>
    </ul>
  </div>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import type { EChartsOption } from 'echarts'
import AnalyticsChart from './AnalyticsChart.vue'

const props = defineProps<{
  rows: { name: string; value: number; color?: string }[]
  busy: boolean
  totalLabel: string
  emptyText?: string
}>()
const formatter = new Intl.NumberFormat('zh-CN')
const palette = ['#168578', '#6b99bb', '#e0b56a', '#8f85b7', '#71bfa7', '#cf7f7e', '#a2b3be', '#82a056']
const hidden = ref<string[]>([])
const coloredRows = computed(() => props.rows.map((row, index) => ({ ...row, color: row.color ?? palette[index % palette.length] })))
const visibleRows = computed(() => coloredRows.value.filter(row => !hidden.value.includes(row.name)))
const visibleTotal = computed(() => visibleRows.value.reduce((sum, row) => sum + row.value, 0))
const hasData = computed(() => props.rows.some(row => row.value > 0))
const option = computed<EChartsOption | null>(() => visibleTotal.value > 0 ? {
  tooltip: {
    trigger: 'item', renderMode: 'richText', confine: true,
    formatter: '{b}\n{c}（{d}%）', backgroundColor: '#fff', borderColor: '#e3ebeb',
    borderWidth: 1, padding: [8, 12], textStyle: { color: '#243b48', fontSize: 12 },
    extraCssText: 'border-radius:10px;box-shadow:0 8px 28px rgba(24,55,61,.1);'
  },
  series: [{
    name: props.totalLabel, type: 'pie', radius: ['64%', '92%'], center: ['50%', '50%'],
    itemStyle: { borderColor: '#fff', borderWidth: 2, borderRadius: 4 },
    label: { show: false }, labelLine: { show: false }, emphasis: { scaleSize: 5 },
    data: visibleRows.value.map(row => ({ name: row.name, value: row.value, itemStyle: { color: row.color } }))
  }]
} : null)

watch(() => props.rows, () => { hidden.value = [] })

function toggle(name: string) {
  hidden.value = hidden.value.includes(name) ? hidden.value.filter(value => value !== name) : [...hidden.value, name]
}
</script>
