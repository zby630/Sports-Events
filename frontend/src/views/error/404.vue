<template>
  <div class="error-page">
    <div class="error-content">
      <h1 class="error-code">404</h1>
      <h2 class="error-title">页面未找到</h2>
      <p class="error-desc">抱歉，您访问的页面不存在或已被移除</p>
      <div class="error-actions">
        <el-button type="primary" @click="goHome">返回首页</el-button>
        <el-button @click="goBack">返回上页</el-button>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { useRouter } from 'vue-router'

const router = useRouter()

function goHome() {
  router.push('/')
}

function goBack() {
  router.go(-1)
}
</script>

<style scoped>
.error-page {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #edf4ef;
  padding: 24px;
}

.error-content {
  text-align: center;
  color: #284d40;
}

.error-code {
  font-size: clamp(100px, 18vw, 150px);
  font-weight: bold;
  margin: 0;
  letter-spacing: 8px;
  color: #a7c7b6;
}

.error-title {
  font-size: 26px;
  margin: 20px 0;
}

.error-desc {
  font-size: 14px;
  opacity: 0.8;
  margin-bottom: 30px;
}

.error-actions {
  display: flex;
  gap: 16px;
  justify-content: center;
}
</style>