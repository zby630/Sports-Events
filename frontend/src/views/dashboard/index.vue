<template>
  <div class="analytics-page">
    <section class="welcome-panel">
      <div class="welcome-copy">
        <span class="welcome-kicker"><span></span> 校园体育 · 赛事工作台</span>
        <h1>欢迎回来，{{ userStore.userInfo?.realName || userStore.userInfo?.username }}</h1>
        <p>{{ userStore.isStudent ? '发现热爱的赛事，记录每一次突破。' : '让赛事有序开展，让每一份热爱都有回响。' }}</p>
        <div class="welcome-meta">
          <el-icon><Calendar /></el-icon>{{ today }}<span class="meta-divider"></span>{{ workspaceLabel }}
        </div>
      </div>
      <AthleticsTrack class="welcome-track" />
    </section>

    <div class="section-heading"><h2>赛事概览</h2><span>实时数据，一目了然</span></div>

    <AnalyticsMetrics :metrics="metrics" :busy="!stats && !overviewFailed" />
    <el-alert v-if="overviewFailed" title="总览指标加载失败" type="warning" :closable="false" show-icon />

    <div class="analytics-grid analytics-grid-priority" :class="{ 'analytics-dashboard-viewer': userStore.isStudent }">
      <section v-if="!userStore.isStudent" class="analytics-panel" aria-labelledby="dashboard-ranking">
        <header class="analytics-panel-header">
          <h2 id="dashboard-ranking">赛事报名 Top 10</h2>
          <span class="analytics-panel-note">报名记录 · 条</span>
        </header>
        <AnalyticsRanking :rows="ranking" :busy="rankingBusy" :empty-text="rankingFailed ? '赛事报名榜加载失败' : undefined" />
      </section>

      <section class="analytics-panel" aria-labelledby="dashboard-status">
        <header class="analytics-panel-header"><h2 id="dashboard-status">赛事状态分布</h2></header>
        <AnalyticsDistribution :rows="statusRows" :busy="statusBusy" total-label="赛事"
          :empty-text="statusFailed ? '赛事状态加载失败' : '暂无赛事状态数据'" />
      </section>
    </div>

    <section class="analytics-panel quick-entry" aria-labelledby="dashboard-shortcuts">
      <header class="analytics-panel-header">
        <h2 id="dashboard-shortcuts">快捷入口</h2>
        <span class="analytics-panel-note">常用功能，快速直达</span>
      </header>
      <nav class="analytics-shortcuts" aria-label="快捷入口">
        <RouterLink v-for="entry in shortcuts" :key="entry.label" :to="entry.to" class="analytics-shortcut">
          <span class="analytics-shortcut-icon" aria-hidden="true">
            <el-icon :size="17"><component :is="entry.icon" /></el-icon>
          </span>
          <span>{{ entry.label }}</span>
          <el-icon class="analytics-shortcut-arrow" aria-hidden="true"><ArrowRight /></el-icon>
        </RouterLink>
      </nav>
    </section>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import type { RouteLocationRaw } from 'vue-router'
import { ArrowRight, Bell, Calendar, Clock, DataAnalysis, Document, Flag, Medal, Trophy, User, VideoPlay } from '@element-plus/icons-vue'
import AthleticsTrack from '@/components/AthleticsTrack.vue'
import AnalyticsDistribution from '@/components/analytics/AnalyticsDistribution.vue'
import AnalyticsMetrics from '@/components/analytics/AnalyticsMetrics.vue'
import AnalyticsRanking from '@/components/analytics/AnalyticsRanking.vue'
import { useUserStore } from '@/stores/user'
import { get } from '@/utils/request'
import { useStudentShortcuts } from '@/router/studentShortcuts'

type DashboardStats = {
  totalEvents: number
  ongoingEvents: number
  totalRegistrations: number
  pendingRegistrations: number
}
type RegistrationRanking = { eventId: number; eventName: string; count: number }
type EventStatus = { status: number; statusName: string; count: number }

const userStore = useUserStore()
const { shortcut } = useStudentShortcuts()
const stats = ref<DashboardStats>()
const overviewFailed = ref(false)
const ranking = ref<RegistrationRanking[]>([])
const rankingBusy = ref(!userStore.isStudent)
const rankingFailed = ref(false)
const statusRows = ref<{ name: string; value: number; color?: string }[]>([])
const statusBusy = ref(true)
const statusFailed = ref(false)
const today = new Intl.DateTimeFormat('zh-CN', {
  year: 'numeric', month: 'long', day: 'numeric', weekday: 'long', timeZone: 'Asia/Shanghai'
}).format(new Date())

const workspaceLabel = computed(() => {
  if (userStore.isSystemAdmin) return '系统管理工作空间'
  if (userStore.isEventOrganizer) return '赛事组织工作空间'
  if (userStore.isCoach) return '教师工作空间'
  return '我的运动空间'
})

const statusColors: Record<number, string> = {
  1: '#8c9ba5',
  2: '#6b99bb',
  3: '#168578',
  4: '#8f85b7',
  5: '#cf7f7e'
}

const metrics = computed(() => [
  { label: '赛事总数', value: stats.value?.totalEvents, unit: '场', tone: 'blue' as const, icon: Trophy },
  { label: '进行中赛事', value: stats.value?.ongoingEvents, unit: '场', tone: 'teal' as const, icon: VideoPlay },
  { label: userStore.isStudent ? '我的报名' : '报名总数', value: stats.value?.totalRegistrations, unit: '条', tone: 'violet' as const, icon: Document },
  { label: '待审核报名', value: stats.value?.pendingRegistrations, unit: '条', tone: 'amber' as const, icon: Clock }
])

const shortcuts = computed(() => {
  const entries: { label: string; icon: typeof Trophy; to: RouteLocationRaw }[] = []
  if (userStore.isSystemAdmin) {
    entries.push(
      { label: '用户与学院管理', icon: User, to: { name: 'Users' } },
      { label: '系统公告', icon: Bell, to: { name: 'News' } },
      { label: '赛事总览', icon: Trophy, to: { name: 'Events' } },
      { label: '统计分析', icon: DataAnalysis, to: '/statistics' }
    )
    return entries
  }
  if (userStore.isEventOrganizer) {
    entries.push(
      { label: '赛事管理', icon: Trophy, to: { name: 'Events' } },
      { label: '报名管理', icon: Document, to: { name: 'Registrations' } },
      { label: '对阵进度', icon: Flag, to: { name: 'Matches' } },
      { label: '成绩公示', icon: Medal, to: { name: 'Results' } },
      { label: '统计分析', icon: DataAnalysis, to: '/statistics' }
    )
    return entries
  }
  if (userStore.isCoach) {
    entries.push({ label: '赛事查看', icon: Trophy, to: { name: 'Events' } })
    if (userStore.isCollegeResponsible) {
      entries.push({ label: '本院报名审核', icon: Document, to: { name: 'Registrations' } })
    }
    entries.push({ label: userStore.isProjectResponsible ? '赛程安排' : '赛程查看', icon: Calendar, to: { name: 'Schedules' } })
    if (userStore.isProjectResponsible) {
      entries.push({ label: '对阵管理', icon: Flag, to: { name: 'Matches' } })
    }
    entries.push(
      { label: '成绩管理', icon: Medal, to: { name: 'Results' } },
      { label: '统计分析', icon: DataAnalysis, to: '/statistics' }
    )
    return entries
  }
  entries.push(
    { label: '赛事浏览', icon: Trophy, to: shortcut({ name: 'Events' }) },
    { label: '我的报名', icon: Document, to: shortcut({ name: 'MyRegistrations' }) },
    { label: '赛程查看', icon: Calendar, to: shortcut({ name: 'Schedules' }) },
    { label: '成绩查询', icon: Medal, to: shortcut({ name: 'StudentResults' }) }
  )
  return entries
})

onMounted(() => {
  void loadStats()
  if (!userStore.isStudent) void loadRanking()
  void loadStatus()
})

async function loadStats() {
  try {
    stats.value = (await get<DashboardStats>('/statistics/dashboard')).data
  } catch {
    overviewFailed.value = true
  }
}

async function loadRanking() {
  try {
    ranking.value = (await get<RegistrationRanking[]>('/statistics/registration-top')).data || []
  } catch {
    rankingFailed.value = true
  } finally {
    rankingBusy.value = false
  }
}

async function loadStatus() {
  try {
    const { data } = await get<EventStatus[]>('/statistics/event-status')
    statusRows.value = (data || []).map(row => ({ name: row.statusName, value: row.count, color: statusColors[row.status] }))
  } catch {
    statusFailed.value = true
  } finally {
    statusBusy.value = false
  }
}
</script>

<style lang="scss" scoped>
.welcome-panel {
  position: relative;
  display: flex;
  align-items: center;
  overflow: hidden;
  min-height: 206px;
  padding: 30px 34px;
  border: 1px solid #dce9e3;
  border-radius: 16px;
  background: linear-gradient(105deg, #e8f1e9, #f4f6ec);
}

.welcome-copy { position: relative; z-index: 1; }
.welcome-kicker { display: flex; align-items: center; gap: 8px; font-size: 11px; letter-spacing: 2px; color: #719084; span { width: 6px; height: 6px; border-radius: 50%; background: #3b937b; } }
.welcome-panel h1 { margin: 17px 0 10px; color: #233f38; font-size: 28px; font-weight: 650; letter-spacing: .5px; }
.welcome-panel p { margin: 0; color: #778b80; line-height: 1.8; font-size: 13px; }
.welcome-meta { display: flex; align-items: center; flex-wrap: wrap; gap: 9px; margin-top: 24px; font-size: 11px; color: #6f887d; .meta-divider { width: 1px; height: 11px; background: #baccc0; margin: 0 3px; } }
.welcome-track { position: absolute; width: 350px; right: 22px; top: -17px; color: #4e9981; }
.section-heading { display: flex; align-items: center; gap: 14px; margin-top: 4px; h2 { font-size: 16px; font-weight: 600; margin: 0; color: var(--app-ink, #243b48); } span { color: #8d9ca2; font-size: 11px; } }

.analytics-dashboard-viewer {
  grid-template-columns: minmax(0, 1fr);
}

.analytics-dashboard-viewer .analytics-distribution {
  max-width: 620px;
  margin-inline: auto;
}

@media (max-width: 1100px) {
  .welcome-track { right: -60px; opacity: .6; }
}

@media (max-width: 760px) {
  .welcome-panel { padding: 25px 22px; min-height: 220px; }
  .welcome-panel h1 { font-size: 23px; }
  .welcome-track { right: -170px; opacity: .25; }
  .welcome-meta { max-width: 250px; line-height: 1.7; }
  .section-heading { gap: 10px; }
}
</style>
