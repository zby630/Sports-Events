<template>
  <div class="page-container statistics-page">
    <el-form :inline="true" class="search-form">
      <el-form-item label="赛事开赛日期">
        <el-date-picker v-model="dateRange" type="daterange" value-format="YYYY-MM-DD"
          start-placeholder="起始日期" end-placeholder="截止日期" />
      </el-form-item>
      <el-form-item>
        <el-button type="primary" :loading="loading" @click="refresh">查询</el-button>
      </el-form-item>
    </el-form>
    <!-- 统计卡片 -->
    <el-row :gutter="20" class="statistics-row mb-20">
      <el-col :xs="12" :sm="12" :lg="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon tone-teal">
            <el-icon size="32"><Trophy /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ overview.totalEvents }}</div>
            <div class="stat-label">赛事总数</div>
          </div>
        </el-card>
      </el-col>
      <el-col :xs="12" :sm="12" :lg="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon tone-green">
            <el-icon size="32"><User /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ overview.totalParticipants }}</div>
            <div class="stat-label">参赛人数</div>
          </div>
        </el-card>
      </el-col>
      <el-col :xs="12" :sm="12" :lg="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon tone-amber">
            <el-icon size="32"><Document /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ overview.totalRegistrations }}</div>
            <div class="stat-label">报名总数</div>
          </div>
        </el-card>
      </el-col>
      <el-col :xs="12" :sm="12" :lg="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon tone-rose">
            <el-icon size="32"><Medal /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ overview.totalResults }}</div>
            <div class="stat-label">成绩记录</div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20" class="statistics-row">
      <!-- 赛事报名Top10 -->
      <el-col :xs="24" :lg="12">
        <el-card shadow="never">
          <template #header>
            <span>赛事报名人数 Top10</span>
          </template>
          <div ref="registrationChartRef" style="height: 400px"></div>
        </el-card>
      </el-col>

      <!-- 成绩分布 -->
      <el-col :xs="24" :lg="12">
        <el-card shadow="never">
          <template #header>
            <div class="card-header">
              <span>成绩分布</span>
              <el-select v-model="selectedEventId" placeholder="选择赛事" size="small" @change="loadScoreDistribution">
                <el-option v-for="item in eventOptions" :key="item.id" :label="item.name" :value="item.id" />
              </el-select>
            </div>
          </template>
          <div ref="scoreChartRef" style="height: 400px"></div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20" class="statistics-row mt-20">
      <!-- 月度趋势 -->
      <el-col :xs="24" :lg="16">
        <el-card shadow="never">
          <template #header>
            <span>月度赛事趋势</span>
          </template>
          <div ref="trendChartRef" style="height: 350px"></div>
        </el-card>
      </el-col>

      <!-- 赛事类型分布 -->
      <el-col :xs="24" :lg="8">
        <el-card shadow="never">
          <template #header>
            <div class="card-header">
              <span>分布</span>
              <el-select v-model="distribution" size="small" @change="loadTypeDistribution">
                <el-option label="赛事类型" value="events" />
                <el-option label="运动项目" value="items" />
                <el-option label="院系参与人数" value="departments" />
              </el-select>
            </div>
          </template>
          <div ref="typeChartRef" style="height: 350px"></div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, onUnmounted, computed } from 'vue'
import * as echarts from 'echarts'
import '@/styles/chartTheme'
import { get } from '@/utils/request'

const registrationChartRef = ref<HTMLElement>()
const scoreChartRef = ref<HTMLElement>()
const trendChartRef = ref<HTMLElement>()
const typeChartRef = ref<HTMLElement>()

let registrationChart: echarts.ECharts | null = null
let scoreChart: echarts.ECharts | null = null
let trendChart: echarts.ECharts | null = null
let typeChart: echarts.ECharts | null = null

const chartObserver = new ResizeObserver(() => handleResize())

const eventOptions = ref<any[]>([])
const selectedEventId = ref<number | null>(null)
const dateRange = ref<[string, string] | null>(null)
const distribution = ref('events')
const loading = ref(false)
const range = computed(() => ({
  startFrom: dateRange.value?.[0],
  startTo: dateRange.value?.[1]
}))

const overview = reactive({
  totalEvents: 0,
  totalParticipants: 0,
  totalRegistrations: 0,
  totalResults: 0
})

onMounted(async () => {
  initCharts()
  ;[registrationChartRef, scoreChartRef, trendChartRef, typeChartRef].forEach(ref => { if (ref.value) chartObserver.observe(ref.value) })
  await refresh()
  
  window.addEventListener('resize', handleResize)
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  chartObserver.disconnect()
  registrationChart?.dispose()
  scoreChart?.dispose()
  trendChart?.dispose()
  typeChart?.dispose()
})

function handleResize() {
  registrationChart?.resize()
  scoreChart?.resize()
  trendChart?.resize()
  typeChart?.resize()
}

async function refresh() {
  loading.value = true
  try {
    await Promise.all([loadEventOptions(), loadOverview()])
    await loadAllChartData()
  } finally {
    loading.value = false
  }
}

async function loadEventOptions() {
  const res = await get('/events', { ...range.value, size: 100 })
  if (res.code === 200) {
    eventOptions.value = res.data.records || []
    if (!eventOptions.value.some(row => row.id === selectedEventId.value)) {
      selectedEventId.value = eventOptions.value[0]?.id ?? null
      scoreChart?.clear()
    }
  }
}

async function loadOverview() {
  const res = await get('/statistics/overview', range.value)
  if (res.code === 200) {
    Object.assign(overview, res.data)
  }
}

function initCharts() {
  if (registrationChartRef.value) {
    registrationChart = echarts.init(registrationChartRef.value, 'campus')
  }
  if (scoreChartRef.value) {
    scoreChart = echarts.init(scoreChartRef.value, 'campus')
  }
  if (trendChartRef.value) {
    trendChart = echarts.init(trendChartRef.value, 'campus')
  }
  if (typeChartRef.value) {
    typeChart = echarts.init(typeChartRef.value, 'campus')
  }
}

async function loadAllChartData() {
  await Promise.all([
    loadRegistrationTop(),
    loadScoreDistribution(),
    loadMonthlyTrend(),
    loadTypeDistribution()
  ])
}

async function loadRegistrationTop() {
  const res = await get('/statistics/registration-top', range.value)
  if (res.code === 200 && registrationChart) {
    const data = res.data || []
    registrationChart.setOption({
      tooltip: {
        trigger: 'axis',
        axisPointer: { type: 'shadow' }
      },
      grid: {
        left: '3%',
        right: '4%',
        bottom: '3%',
        containLabel: true
      },
      xAxis: {
        type: 'value'
      },
      yAxis: {
        type: 'category',
        data: data.map((item: any) => item.eventName).reverse(),
        axisLabel: {
          width: 100,
          overflow: 'truncate'
        }
      },
      series: [{
        name: '报名人数',
        type: 'bar',
        data: data.map((item: any) => item.count).reverse(),
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
            { offset: 0, color: '#97cbb9' },
            { offset: 1, color: '#168578' }
          ])
        }
      }]
    })
  }
}

async function loadScoreDistribution() {
  if (!selectedEventId.value) return
  const res = await get('/statistics/score-distribution', { eventId: selectedEventId.value })
  if (res.code === 200 && scoreChart) {
    const data = res.data || []
    scoreChart.setOption({
      tooltip: {
        trigger: 'item',
        formatter: '{b}: {c} ({d}%)'
      },
      legend: {
        type: 'scroll',
        bottom: 0
      },
      series: [{
        name: '名次分布',
        type: 'pie',
        radius: ['43%', '66%'],
        center: ['50%', '44%'],
        avoidLabelOverlap: true,
        itemStyle: {
          borderRadius: 10,
          borderColor: '#fff',
          borderWidth: 2
        },
        label: {
          show: true,
          formatter: '{b}: {c}'
        },
        data: data.map((item: any) => ({
          name: item.rankRange,
          value: item.count
        }))
      }]
    })
  }
}

async function loadMonthlyTrend() {
  const res = await get('/statistics/monthly-trend', range.value)
  if (res.code === 200 && trendChart) {
    const data = res.data || []
    trendChart.setOption({
      tooltip: {
        trigger: 'axis'
      },
      legend: {
        data: ['赛事数', '报名数', '参赛人数']
      },
      grid: {
        left: '3%',
        right: '4%',
        bottom: '3%',
        containLabel: true
      },
      xAxis: {
        type: 'category',
        boundaryGap: false,
        data: data.map((item: any) => item.month)
      },
      yAxis: {
        type: 'value'
      },
      series: [
        {
          name: '赛事数',
          type: 'line',
          smooth: true,
          data: data.map((item: any) => item.eventCount),
          areaStyle: { opacity: 0.08 }
        },
        {
          name: '报名数',
          type: 'line',
          smooth: true,
          data: data.map((item: any) => item.registrationCount),
          areaStyle: { opacity: 0.08 }
        },
        {
          name: '参赛人数',
          type: 'line',
          smooth: true,
          data: data.map((item: any) => item.participantCount),
          areaStyle: { opacity: 0.08 }
        }
      ]
    })
  }
}

async function loadTypeDistribution() {
  if (distribution.value !== 'events') {
    const res = await get<Record<string, Record<string, number>>>('/statistics/participation', range.value)
    const names: Record<string, string> = { TRACK: '径赛', FIELD: '田赛', BALL: '球类', WATER: '水上', OTHER: '其他' }
    const data = Object.entries(res.data[distribution.value] || {}).map(([key, value]) => ({
      name: distribution.value === 'items' ? names[key] || key : key, value
    }))
    typeChart?.clear()
    typeChart?.setOption({
      tooltip: { trigger: 'item' },
      legend: { type: 'scroll', bottom: 0 },
      series: [{ type: 'pie', radius: ['28%', '60%'], data }]
    })
    return
  }
  typeChart?.clear()
  const res = await get('/statistics/type-distribution', range.value)
  if (res.code === 200 && typeChart) {
    const data = res.data || []
    typeChart.setOption({
      tooltip: {
        trigger: 'item',
        formatter: '{b}: {c} ({d}%)'
      },
      series: [{
        name: '赛事类型',
        type: 'pie',
        radius: '70%',
        data: data.map((item: any) => ({
          name: item.typeName,
          value: item.count
        })),
        emphasis: {
          itemStyle: {
            shadowBlur: 10,
            shadowOffsetX: 0,
            shadowColor: 'rgba(24, 55, 61, 0.12)'
          }
        }
      }]
    })
  }
}
</script>

<style lang="scss" scoped>
.statistics-row { row-gap: 20px; }
.stat-card { :deep(.el-card__body) { display: flex; align-items: center; gap: 16px; padding: 23px 22px; } }
.stat-icon { width: 48px; height: 48px; flex: none; border-radius: 14px; display: grid; place-items: center; :deep(.el-icon) { font-size: 23px; } }
.tone-teal { background: #e5f2ef; color: #278f7f; } .tone-green { background: #edf3e5; color: #82a056; }
.tone-amber { background: #faf2e2; color: #c49b48; } .tone-rose { background: #f8ebed; color: #c67c87; }
.stat-value { font-size: 29px; font-weight: 650; color: #2a434b; line-height: 1.2; font-variant-numeric: tabular-nums; }
.stat-label { font-size: 12px; color: #8a9a9e; margin-top: 7px; }
.card-header { display: flex; justify-content: space-between; align-items: center; gap: 14px; font-size: 14px; .el-select { width: 170px; } }
@media (max-width: 760px) { .stat-card :deep(.el-card__body) { padding: 17px 14px; gap: 10px; } .stat-icon { width: 36px; height: 36px; border-radius: 10px; :deep(.el-icon) { font-size: 20px; } } .stat-value { font-size: 25px; } .stat-label { font-size: 11px; } .card-header { flex-wrap: wrap; } }
</style>
