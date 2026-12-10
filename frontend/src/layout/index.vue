<template>
  <el-container class="layout-container">
    <!-- 侧边栏 -->
    <button v-if="isCompact && mobileOpen" class="nav-backdrop" aria-label="关闭导航" @click="mobileOpen = false"></button>
    <el-aside :width="isCompact ? '232px' : isCollapse ? '72px' : '232px'" class="layout-aside"
      :class="{ 'is-mobile-open': mobileOpen, 'is-collapsed': isCollapse && !isCompact }"
      :inert="isCompact && !mobileOpen">
      <div class="logo">
        <img :src="logo" alt="logo" class="logo-img" />
        <div v-show="!isCollapse || isCompact" class="logo-text">校园体育<span>赛事管理平台</span></div>
      </div>
      <div v-show="!isCollapse || isCompact" class="nav-label">工作空间</div>
      <el-menu
        :default-active="activeMenu"
        :collapse="isCollapse && !isCompact"
        :collapse-transition="false"
        router
      >
        <template v-for="route in menuRoutes" :key="route.path">
          <el-menu-item v-if="!route.meta?.hidden" :index="route.path" :route="menuTarget(route)">
            <el-icon><component :is="route.meta?.icon" /></el-icon>
            <template #title>{{ displayTitle(route.meta, route.name) }}</template>
          </el-menu-item>
        </template>
      </el-menu>
      <div class="aside-footer"><span class="brand-dot"></span><span v-show="!isCollapse || isCompact">热爱运动 · 共赴赛场</span></div>
    </el-aside>

    <el-container class="layout-workspace">
      <!-- 头部 -->
      <el-header class="layout-header">
        <div class="header-left">
          <button class="collapse-btn" :aria-label="(isCompact ? mobileOpen : !isCollapse) ? '收起导航' : '展开导航'"
            :aria-expanded="isCompact ? mobileOpen : !isCollapse" @click="toggleCollapse">
            <el-icon><Fold v-if="isCompact ? mobileOpen : !isCollapse" /><Expand v-else /></el-icon>
          </button>
          <el-breadcrumb separator="/">
            <el-breadcrumb-item :to="{ path: '/' }">首页</el-breadcrumb-item>
            <el-breadcrumb-item v-if="userStore.isStudent && currentRoute.name === 'EventDetail'" :to="{ name: 'Events' }">
              赛事浏览
            </el-breadcrumb-item>
            <el-breadcrumb-item v-if="currentRoute.path !== '/dashboard' && currentRoute.meta?.title">
              {{ displayTitle(currentRoute.meta, currentRoute.name) }}
            </el-breadcrumb-item>
          </el-breadcrumb>
          <el-button v-if="returnLabel" :icon="ArrowLeft" size="small" class="shortcut-return"
            @click="returnToSource">{{ returnLabel }}</el-button>
          <el-button v-else-if="showHomeReturn" :icon="ArrowLeft" size="small" class="shortcut-return"
            @click="router.replace({ name: 'Dashboard' })">返回首页</el-button>
        </div>
        <div class="header-right">
          <div class="header-badges">
            <span v-for="badge in identityBadges" :key="badge.text" class="header-role" :class="`is-${badge.type}`">
              {{ badge.text }}
            </span>
          </div>
          <el-dropdown @command="handleCommand">
            <span class="user-info" tabindex="0" role="button" aria-label="账号菜单">
              <el-avatar :size="32" :src="userStore.userInfo?.avatar">
                {{ userStore.userInfo?.realName?.charAt(0) }}
              </el-avatar>
              <span class="username">{{ userStore.userInfo?.realName }}</span>
              <el-icon><ArrowDown /></el-icon>
            </span>
            <template #dropdown>
              <el-dropdown-menu>
                <el-dropdown-item command="profile">个人中心</el-dropdown-item>
                <el-dropdown-item command="password">修改密码</el-dropdown-item>
                <el-dropdown-item divided command="logout">退出登录</el-dropdown-item>
              </el-dropdown-menu>
            </template>
          </el-dropdown>
        </div>
      </el-header>

      <!-- 主内容区 -->
      <el-main class="layout-main">
        <div v-if="pageDescription" class="page-intro">
          <div><span class="page-eyebrow">校园体育 / {{ roleLabel }}</span><h1>{{ displayTitle(currentRoute.meta, currentRoute.name) }}</h1><p>{{ pageDescription }}</p></div>
          <span class="page-intro-mark" aria-hidden="true"><el-icon><component :is="currentRoute.meta?.icon || 'Trophy'" /></el-icon></span>
        </div>
        <el-alert v-if="userStore.isStaff && responsibilityHint" class="mb-10" type="info" show-icon :closable="false"
          :title="responsibilityHint" />
        <router-view v-slot="{ Component }">
          <transition name="fade" mode="out-in">
            <component :is="Component" />
          </transition>
        </router-view>
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import logo from '@/assets/logo.svg'
import { useRoute, useRouter } from 'vue-router'
import type { RouteMeta, RouteRecordRaw } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { ElMessageBox } from 'element-plus'
import { ArrowLeft } from '@element-plus/icons-vue'
import { useStudentShortcuts } from '@/router/studentShortcuts'

const route = useRoute()
const router = useRouter()
const userStore = useUserStore()
const { shortcut, returnLabel, returnToSource } = useStudentShortcuts()

const isCollapse = ref(false)
const isCompact = ref(window.matchMedia('(max-width: 760px)').matches)
const mobileOpen = ref(false)
const compactMedia = window.matchMedia('(max-width: 760px)')
function updateCompact() { isCompact.value = compactMedia.matches; mobileOpen.value = false }
onMounted(() => compactMedia.addEventListener('change', updateCompact))
onUnmounted(() => compactMedia.removeEventListener('change', updateCompact))
watch(() => route.path, () => { mobileOpen.value = false })
const roleLabel = computed(() => ({ ADMIN: '系统管理员', EVENT_ADMIN: '赛事组织者', TEACHER: '教师', STUDENT: '学生' }[userStore.userInfo?.role || ''] || '校园体育'))
const pageDescription = computed(() => ({
  News: userStore.isSystemAdmin
    ? '发布和维护全平台系统公告，及时同步校园体育运行通知。'
    : userStore.isEventOrganizer
      ? '发布赛事动态与比赛通知，让校园体育信息及时传达。'
      : '了解赛事动态，及时获取校园体育新闻与通知。',
  Registrations: '集中查看参赛报名，跟进审核进度与参赛名单。',
  MyRegistrations: '查看我的参赛项目，掌握每一份报名的审核进度。',
  Results: '记录每一次拼搏，管理项目成绩与公示信息。',
  StudentResults: '查看比赛成绩与排名，见证每一次进步。',
  Users: '管理平台账号与学院信息，协同开展校园赛事。',
  Statistics: '从赛事到参与情况，通过数据了解校园体育。',
  Profile: '管理个人资料与账号信息。'
} as Record<string, string>)[String(route.name)] || '')

const responsibilityHint = computed(() => {
  const name = String(route.name)
  if (name === 'Users') return userStore.isSystemAdmin ? '账号与学院信息由系统管理员维护。' : '可查看账号与学院信息；维护操作由系统管理员负责。'
  if (name === 'Registrations') return '可查看全部报名；赛事组织者审核公开赛报名，学院负责人审核本学院代表赛报名。'
  if (name === 'Matches' || name === 'Schedules') return '可查看全部赛程与对阵；项目裁判只维护本人负责的项目。'
  if (name === 'SportItems') return '可查看全部项目与负责人；赛事组织者维护项目并指派项目裁判。'
  return ''
})
const activeMenu = computed(() => {
  if (userStore.isEventOrganizer && route.name === 'SportItems' && route.query.fromSchedule === '1') return 'schedules'
  return String(route.meta.activeMenu || route.path.slice(1))
})
const currentRoute = computed(() => route)
const identityBadges = computed(() => {
  const badges: { text: string; type: 'info' | 'primary' | 'success' | 'warning' }[] = []
  if (userStore.isSystemAdmin) {
    badges.push({ text: '系统管理员', type: 'warning' })
  } else if (userStore.isEventOrganizer) {
    badges.push({ text: '赛事组织者', type: 'primary' })
  } else if (userStore.isCoach) {
    if (userStore.isCollegeResponsible) {
      badges.push({ text: userStore.userInfo?.college ? `${userStore.userInfo.college}负责人` : '学院负责人', type: 'success' })
    }
    if (userStore.isProjectResponsible) {
      badges.push({ text: `项目裁判 (${userStore.assignedProjectCount})`, type: 'primary' })
    }
    if (!badges.length) badges.push({ text: '教师', type: 'info' })
  } else if (userStore.isStudent) {
    badges.push({ text: '学生', type: 'info' })
  }
  return badges
})
function displayTitle(meta?: RouteMeta, _routeName?: unknown) {
  if (userStore.isStudent && meta?.studentTitle) return meta.studentTitle
  return meta?.title
}
const showHomeReturn = computed(() => userStore.isStudent && route.name !== 'Dashboard' && route.name !== 'EventDetail'
  && !(route.name === 'StudentResults' && route.query.tab === 'published' && route.query.sportItemId))

// 根据角色过滤菜单
const menuRoutes = computed(() => {
  const routes = router.options.routes.find(r => r.path === '/')?.children || []
  const userRole = userStore.userInfo?.role

  return routes.filter(r => {
    if (r.meta?.hidden) return false
    const roles = r.meta?.roles as string[] | undefined
    if (!roles || roles.length === 0) return true
    return userRole && roles.includes(userRole)
  })
})

function toggleCollapse() {
  if (isCompact.value) mobileOpen.value = !mobileOpen.value
  else isCollapse.value = !isCollapse.value
}

function menuTarget(item: RouteRecordRaw) {
  if (!item.name || item.name === 'Dashboard' || item.path === activeMenu.value) return { path: '/' + item.path }
  return shortcut({ name: item.name })
}

function handleCommand(command: string) {
  switch (command) {
    case 'profile':
      router.push(route.name === 'Profile' ? { name: 'Profile' } : shortcut({ name: 'Profile' }))
      break
    case 'password':
      if (route.name === 'Profile') router.replace({ name: 'Profile', query: { tab: 'password' } })
      else router.push(shortcut({ name: 'Profile', query: { tab: 'password' } }))
      break
    case 'logout':
      ElMessageBox.confirm('确定要退出登录吗？', '提示', {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }).then(() => {
        userStore.logout()
        router.push('/login')
      }).catch(() => {})
      break
  }
}
</script>

<style lang="scss" scoped>
.layout-container { height: 100%; }
.layout-workspace { min-width: 0; }
.layout-aside {
  display: flex; flex-direction: column; flex-shrink: 0; background: #142e37; transition: width .22s; overflow: hidden;
  .logo { min-height: 98px; display: flex; gap: 12px; align-items: center; padding: 0 26px; }
  .logo-img { width: 36px; height: 36px; flex: none; }
  .logo-text { font-size: 19px; color: #f2f8f6; font-weight: 650; white-space: nowrap; letter-spacing: 1px;
    span { display: block; margin-top: 5px; color: #8ca6ad; font-size: 11px; font-weight: 400; letter-spacing: 3px; }
  }
  .nav-label { padding: 5px 30px 16px; color: #758f98; font-size: 11px; letter-spacing: 2px; }
  .el-menu { --el-menu-bg-color: transparent; --el-menu-text-color: #a4bac1; --el-menu-active-color: #b5ebd9; --el-menu-hover-bg-color: #203e47; border: 0; flex: 1; overflow: auto; padding: 0 14px; }
  :deep(.el-menu-item) { height: 48px; line-height: 48px; border-radius: 9px; margin-bottom: 7px; padding: 0 16px !important; font-size: 14px;
    .el-icon { font-size: 19px; margin-right: 12px; }
    &.is-active { background: #275148; color: #c9f2df; font-weight: 600; box-shadow: inset 3px 0 #76cbaa; }
  }
  .aside-footer { display: flex; align-items: center; gap: 9px; min-height: 70px; padding: 16px 28px; border-top: 1px solid #29424a; color: #819da5; font-size: 11px; white-space: nowrap; }
  .brand-dot { width: 6px; height: 6px; border-radius: 50%; background: #79bfa7; flex: none; }
  &.is-collapsed { .logo { padding: 0 18px; } .el-menu { padding: 0 10px; } :deep(.el-menu-item) { padding: 0 14px !important; .el-icon { margin: 0; } } .aside-footer { justify-content: center; padding: 16px; } }
}
.layout-header { min-height: 72px; height: auto; padding: 12px 30px; background: #fff; border-bottom: 1px solid #e5eded; display: flex; align-items: center; justify-content: space-between; gap: 16px; }
.header-left { display: flex; flex-wrap: wrap; align-items: center; gap: 16px; min-width: 0; .el-breadcrumb { line-height: 1.6; font-size: 13px; } }
.collapse-btn { width: 34px; height: 34px; flex: none; display: grid; place-items: center; border: 1px solid #e8eeee; border-radius: 9px; color: #687f88; background: #fff; cursor: pointer; .el-icon { font-size: 18px; } &:hover { color: #168578; background: #f2f8f6; } }
.header-right { display: flex; align-items: center; gap: 17px; flex: none; }
.header-badges { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.header-role {
  padding: 4px 10px; color: #668178; background: #f1f7f4; border: 1px solid #e4eee8; border-radius: 5px; font-size: 11px; white-space: nowrap;
  &.is-primary { color: #167b70; background: #eaf4f2; border-color: #cfe4df; }
  &.is-success { color: #28765d; background: #edf5f1; border-color: #c9e1d5; }
  &.is-warning { color: #926622; background: #faf5eb; border-color: #ead9c0; }
  &.is-info { color: #63707b; background: #f3f5f7; border-color: #dce2e6; }
}
.user-info { display: flex; align-items: center; gap: 9px; cursor: pointer; .username { color: #3a525c; font-size: 13px; } .el-icon { color: #95a6ad; font-size: 12px; } }
.layout-main { padding: 28px 30px; background: var(--app-canvas); }
.page-intro { display: flex; justify-content: space-between; align-items: center; gap: 16px; margin-bottom: 24px;
  .page-eyebrow { font-size: 11px; color: #7d9798; letter-spacing: 1px; }
  h1 { margin: 8px 0; font-size: 26px; color: #243b48; font-weight: 650; letter-spacing: .5px; }
  p { margin: 0; color: #819198; font-size: 13px; line-height: 1.7; }
  .page-intro-mark { width: 50px; height: 50px; flex: none; border-radius: 15px; display: grid; place-items: center; color: #7aa698; background: #e7f0eb; font-size: 24px; }
}
.fade-enter-active, .fade-leave-active { transition: opacity .15s ease; }
.fade-enter-from, .fade-leave-to { opacity: 0; }
.nav-backdrop { position: fixed; inset: 0; z-index: 1999; background: rgb(14 34 42 / 35%); border: 0; }
@media (max-width: 1100px) { .layout-main { padding: 22px; } .layout-header { padding: 12px 22px; } }
@media (max-width: 760px) {
  .layout-aside { position: fixed; top: 0; bottom: 0; left: 0; z-index: 2000; transform: translateX(-100%); transition: transform .22s; &.is-mobile-open { transform: translateX(0); } }
  .layout-header { min-height: 64px; padding: 10px 16px; gap: 10px; }
  .header-left { gap: 8px 12px; .shortcut-return { margin: 0; } }
  .header-right { gap: 8px; }
  .header-badges, .header-role { display: none; }
  .user-info .username { display: none; }
  .layout-main { padding: 18px 14px; }
  .page-intro { margin-bottom: 18px; h1 { font-size: 23px; } .page-intro-mark { display: none; } }
}
</style>
