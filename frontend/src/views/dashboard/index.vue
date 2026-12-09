<template>
  <div class="dashboard-container">
    <section class="welcome-panel">
      <div class="welcome-copy"><span class="welcome-kicker"><span></span> 校园体育 · 赛事工作台</span>
        <h1>欢迎回来，{{ userStore.userInfo?.realName || userStore.userInfo?.username }}</h1>
        <p>{{ userStore.isStudent ? '发现热爱的赛事，记录每一次突破。' : '让赛事有序开展，让每一份热爱都有回响。' }}</p>
        <div class="welcome-meta"><el-icon><Calendar /></el-icon>{{ today }}<span class="meta-divider"></span>{{ userStore.isStudent ? '我的运动空间' : userStore.isCoach ? '教练工作空间' : '赛事管理工作空间' }}</div>
      </div>
      <AthleticsTrack class="welcome-track" />
    </section>
    <div class="section-heading"><h2>赛事概览</h2><span>实时数据，一目了然</span></div>
    <!-- 统计卡片 -->
    <el-row :gutter="20" class="stat-cards">
      <el-col :xs="12" :sm="12" :lg="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon tone-teal">
            <el-icon><Trophy /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.totalEvents }}</div>
            <div class="stat-label">赛事总数</div>
          </div>
        </el-card>
      </el-col>
      <el-col :xs="12" :sm="12" :lg="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon tone-green">
            <el-icon><VideoPlay /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.ongoingEvents }}</div>
            <div class="stat-label">进行中赛事</div>
          </div>
        </el-card>
      </el-col>
      <el-col :xs="12" :sm="12" :lg="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon tone-amber">
            <el-icon><Document /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.totalRegistrations }}</div>
            <div class="stat-label">{{ userStore.isStudent ? '我的报名' : '报名总数' }}</div>
          </div>
        </el-card>
      </el-col>
      <el-col :xs="12" :sm="12" :lg="6">
        <el-card shadow="hover" class="stat-card">
          <div class="stat-icon tone-rose">
            <el-icon><Clock /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-value">{{ stats.pendingRegistrations }}</div>
            <div class="stat-label">待审核报名</div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 图表区域 -->
    <el-row :gutter="20" class="chart-row">
      <el-col v-if="!userStore.isStudent" :xs="24" :lg="14">
        <el-card shadow="hover">
          <template #header>
            <div class="chart-heading"><span>赛事报名人数 <small>TOP 10</small></span><span class="chart-caption">报名热度排行</span></div>
          </template>
          <div ref="registrationChartRef" class="chart-container"></div>
        </el-card>
      </el-col>
      <el-col :xs="24" :lg="userStore.isStudent ? 24 : 10">
        <el-card shadow="hover">
          <template #header>
            <div class="chart-heading"><span>赛事状态分布</span><span class="chart-caption">全局赛事概况</span></div>
          </template>
          <div ref="statusChartRef" class="chart-container"></div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 快捷入口 -->
    <el-row :gutter="20" class="quick-entry">
      <el-col :span="24">
        <el-card shadow="hover">
          <template #header>
            <div class="chart-heading"><span>快捷入口</span><span class="chart-caption">常用功能，快速直达</span></div>
          </template>
          <div class="entry-list">
            <button type="button" class="entry-item" @click="router.push(shortcut({ name: 'Events' }))">
              <el-icon><Trophy /></el-icon>
              <span>{{ userStore.isStudent ? '赛事浏览' : '赛事管理' }}</span>
            </button>
            <button v-if="!userStore.isCoach || userStore.isCollegeResponsible" class="entry-item" type="button"
              @click="router.push(shortcut({ name: userStore.isStudent ? 'MyRegistrations' : 'Registrations' }))">
              <el-icon><Document /></el-icon>
              <span>{{ userStore.isStudent ? '我的报名' : '报名管理' }}</span>
            </button>
            <button type="button" class="entry-item" @click="router.push(shortcut({ name: 'Schedules' }))">
              <el-icon><Calendar /></el-icon>
              <span>{{ userStore.isAdmin ? '赛程安排' : '赛程查看' }}</span>
            </button>
            <button type="button" class="entry-item" @click="router.push(shortcut({ name: userStore.isStudent ? 'StudentResults' : 'Results' }))">
              <el-icon><Medal /></el-icon>
              <span>{{ userStore.isStudent ? '成绩查询' : '成绩管理' }}</span>
            </button>
            <button v-if="!userStore.isStudent" type="button" class="entry-item" @click="router.push('/statistics')">
              <el-icon><DataAnalysis /></el-icon>
              <span>统计分析</span>
            </button>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import AthleticsTrack from '@/components/AthleticsTrack.vue'
import { useUserStore } from '@/stores/user'
import { useRouter } from 'vue-router'
import * as echarts from 'echarts'
import '@/styles/chartTheme'
import { get } from '@/utils/request'
import { useStudentShortcuts } from '@/router/studentShortcuts'

const today = new Intl.DateTimeFormat('zh-CN', { year: 'numeric', month: 'long', day: 'numeric', weekday: 'long' }).format(new Date())
const router = useRouter()
const userStore = useUserStore()
const { shortcut } = useStudentShortcuts()

const stats = ref({
  totalEvents: 0,
  ongoingEvents: 0,
  totalRegistrations: 0,
  pendingRegistrations: 0,
  totalResults: 0
})

const registrationChartRef = ref<HTMLElement>()
const statusChartRef = ref<HTMLElement>()
let registrationChart: echarts.ECharts | null = null
let statusChart: echarts.ECharts | null = null
const chartObserver = new ResizeObserver(() => handleResize())

onMounted(async () => {
  await loadStats()
  await loadCharts()
  window.addEventListener('resize', handleResize)
  if (registrationChartRef.value) chartObserver.observe(registrationChartRef.value)
  if (statusChartRef.value) chartObserver.observe(statusChartRef.value)
})

onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
  chartObserver.disconnect()
  registrationChart?.dispose()
  statusChart?.dispose()
})

function handleResize() {
  registrationChart?.resize()
  statusChart?.resize()
}

async function loadStats() {
  try {
    const res = await get('/statistics/dashboard')
    if (res.code === 200) {
      stats.value = res.data
    }
  } catch (error) {
    console.error('加载统计数据失败', error)
  }
}

async function loadCharts() {
  // 报名人数 Top10 图表
  if (!userStore.isStudent && registrationChartRef.value) {
    registrationChart = echarts.init(registrationChartRef.value, 'campus')
    try {
      const res = await get('/statistics/registration-top')
      if (res.code === 200) {
        const data = res.data || []
        registrationChart.setOption({
          tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
          grid: { left: 8, right: 30, top: 8, bottom: 8, containLabel: true },
          xAxis: { type: 'value', minInterval: 1 },
          yAxis: {
            type: 'category', inverse: true,
            data: data.map((item: any) => item.eventName),
            axisLine: { show: false },
            axisLabel: { width: 120, overflow: 'truncate', fontSize: 11, margin: 14 }
          },
          series: [{
            name: '报名人数', type: 'bar', barMaxWidth: 14,
            data: data.map((item: any) => item.count),
            label: { show: true, position: 'right', color: '#6c8088', fontSize: 11 },
            itemStyle: { color: new echarts.graphic.LinearGradient(0, 0, 1, 0, [
              { offset: 0, color: '#97cbb9' }, { offset: 1, color: '#168578' }
            ]) }
          }]
        })
      }
    } catch (error) {
      console.error('加载报名统计失败', error)
    }
  }

  // 赛事状态分布图表
  if (statusChartRef.value) {
    statusChart = echarts.init(statusChartRef.value, 'campus')
    try {
      const res = await get('/statistics/event-status')
      if (res.code === 200) {
        const data = res.data || []
        statusChart.setOption({
          tooltip: { trigger: 'item' },
          legend: { bottom: 0, type: 'scroll' },
          series: [{
            type: 'pie',
            radius: ['48%', '69%'],
            center: ['50%', '44%'],
            label: { show: false },
            emphasis: { label: { show: true, fontSize: 15, fontWeight: 600 } },
            data: data.map((item: any) => ({
              name: item.statusName,
              value: item.count
            })),

          }]
        })
      }
    } catch (error) {
      console.error('加载状态统计失败', error)
    }
  }
}
</script>

<style lang="scss" scoped>
.dashboard-container { min-width: 0; }
.welcome-panel { position: relative; display: flex; align-items: center; overflow: hidden; min-height: 206px; margin-bottom: 26px; padding: 30px 34px; border: 1px solid #dce9e3; border-radius: 16px; background: linear-gradient(105deg, #e8f1e9, #f4f6ec); }
.welcome-copy { position: relative; z-index: 1; }
.welcome-kicker { display: flex; align-items: center; gap: 8px; font-size: 11px; letter-spacing: 2px; color: #719084; span { width: 6px; height: 6px; border-radius: 50%; background: #3b937b; } }
.welcome-panel h1 { margin: 17px 0 10px; color: #233f38; font-size: 28px; font-weight: 650; letter-spacing: .5px; }
.welcome-panel p { margin: 0; color: #778b80; line-height: 1.8; font-size: 13px; }
.welcome-meta { display: flex; align-items: center; flex-wrap: wrap; gap: 9px; margin-top: 24px; font-size: 11px; color: #6f887d; .meta-divider { width: 1px; height: 11px; background: #baccc0; margin: 0 3px; } }
.welcome-track { position: absolute; width: 350px; right: 22px; top: -17px; color: #4e9981; }
.section-heading { display: flex; align-items: center; gap: 14px; margin-bottom: 14px; h2 { font-size: 16px; font-weight: 600; margin: 0; } span { color: #8d9ca2; font-size: 11px; } }
.stat-cards { row-gap: 16px; margin-bottom: 24px; }
.stat-card {
  :deep(.el-card__body) { display: flex; align-items: center; gap: 16px; padding: 23px 22px; }
  .stat-icon { width: 48px; height: 48px; flex: none; border-radius: 14px; display: grid; place-items: center; font-size: 23px; }
  .tone-teal { background: #e5f2ef; color: #278f7f; } .tone-green { background: #edf3e5; color: #82a056; }
  .tone-amber { background: #faf2e2; color: #c49b48; } .tone-rose { background: #f8ebed; color: #c67c87; }
  .stat-value { font-size: 29px; line-height: 1.2; font-weight: 650; letter-spacing: -.8px; color: #2a434b; font-variant-numeric: tabular-nums; }
  .stat-label { margin-top: 7px; font-size: 12px; color: #8a9a9e; }
}
.chart-row { margin-bottom: 22px; row-gap: 20px; }
.chart-heading { display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px; font-size: 14px; small { font-size: 9px; font-weight: 500; padding: 3px 6px; margin-left: 8px; border-radius: 4px; color: #168578; background: #eaf4f2; } }
.chart-caption { color: #98a6ab; font-size: 11px; font-weight: 400; }
.chart-container { height: 310px; }
.entry-list { display: grid; grid-template-columns: repeat(auto-fit, minmax(130px, 1fr)); gap: 14px; }
.entry-item { display: flex; flex-direction: column; justify-content: center; align-items: center; gap: 12px; padding: 20px 12px; min-height: 106px; border: 1px solid #eaf0ee; border-radius: 10px; background: #f9fbfa; cursor: pointer; color: #536e69; font-size: 13px; transition: background .18s, border-color .18s;
  .el-icon { font-size: 25px; color: #509c8c; }
  &:hover { border-color: #b9d9cd; background: #edf6f0; }
}
@media (max-width: 1100px) { .welcome-track { right: -60px; opacity: .6; } }
@media (max-width: 760px) {
  .welcome-panel { padding: 25px 22px; min-height: 220px; margin-bottom: 22px; }
  .welcome-panel h1 { font-size: 23px; } .welcome-track { right: -170px; opacity: .25; }
  .welcome-meta { max-width: 250px; line-height: 1.7; }
  .stat-cards { row-gap: 12px; margin-bottom: 22px; }
  .stat-card :deep(.el-card__body) { padding: 17px 14px; gap: 11px; }
  .stat-card .stat-icon { width: 36px; height: 36px; border-radius: 10px; font-size: 20px; }
  .stat-card .stat-value { font-size: 25px; } .stat-card .stat-label { font-size: 11px; }
  .entry-list { grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px; }
  .entry-item { min-height: 95px; padding: 16px 10px; }
  .section-heading { gap: 10px; }
}
</style>
