<template>
  <div class="register-container">
    <div class="register-box">
      <div class="register-header">
        <span class="register-eyebrow">校园体育 · CAMPUS SPORTS</span><h1>开启你的运动之旅</h1>
        <p>完善个人资料，加入校园赛事</p>
      </div>
      <el-form
        ref="formRef"
        :model="registerForm"
        :rules="rules"
        class="register-form"
        label-position="top"
      >
        <el-form-item label="用户名" prop="username">
          <el-input v-model="registerForm.username" placeholder="请输入用户名" />
        </el-form-item>
        <el-form-item label="密码" prop="password">
          <el-input v-model="registerForm.password" type="password" placeholder="请输入密码" show-password />
        </el-form-item>
        <el-form-item label="确认密码" prop="confirmPassword">
          <el-input v-model="registerForm.confirmPassword" type="password" placeholder="请再次输入密码" show-password />
        </el-form-item>
        <el-form-item label="真实姓名" prop="realName">
          <el-input v-model="registerForm.realName" placeholder="请输入真实姓名" />
        </el-form-item>
        <el-form-item label="学号" prop="studentNo">
          <el-input v-model="registerForm.studentNo" placeholder="请输入学号" />
        </el-form-item>
        <el-form-item label="学院" prop="collegeId">
          <el-select v-model="registerForm.collegeId" clearable filterable placeholder="请选择学院" style="width: 100%">
            <el-option v-for="college in colleges" :key="college.id" :label="college.name" :value="college.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="班级" prop="className">
          <el-input v-model="registerForm.className" placeholder="请输入班级" />
        </el-form-item>
        <el-form-item label="手机号" prop="phone">
          <el-input v-model="registerForm.phone" placeholder="请输入手机号" />
        </el-form-item>
        <el-form-item label="性别" prop="gender">
          <el-radio-group v-model="registerForm.gender">
            <el-radio value="M">男</el-radio>
            <el-radio value="F">女</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" :loading="loading" @click="handleRegister">注 册</el-button>
          <el-button @click="router.push('/login')">返回登录</el-button>
        </el-form-item>
      </el-form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { useUserStore } from '@/stores/user'
import { ElMessage, FormInstance, FormRules } from 'element-plus'
import { get } from '@/utils/request'

const router = useRouter()
const userStore = useUserStore()

const formRef = ref<FormInstance>()
const loading = ref(false)
const colleges = ref<{ id: number; name: string }[]>([])
onMounted(async () => {
  try {
    colleges.value = (await get<{ id: number; name: string }[]>('/colleges')).data
  } catch {
    // 请求错误由全局提示处理
  }
})

const registerForm = reactive({
  username: '',
  password: '',
  confirmPassword: '',
  realName: '',
  studentNo: '',
  collegeId: undefined as number | undefined,
  className: '',
  phone: '',
  gender: 'M'
})

const validateConfirmPassword = (_rule: any, value: string, callback: any) => {
  if (value !== registerForm.password) {
    callback(new Error('两次输入的密码不一致'))
  } else {
    callback()
  }
}

const rules: FormRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 4, max: 20, message: '用户名长度为4-20个字符', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, max: 20, message: '密码长度为6-20个字符', trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, message: '请再次输入密码', trigger: 'blur' },
    { validator: validateConfirmPassword, trigger: 'blur' }
  ],
  realName: [
    { required: true, message: '请输入真实姓名', trigger: 'blur' }
  ]
}

async function handleRegister() {
  if (!formRef.value) return

  await formRef.value.validate(async (valid) => {
    if (!valid) return

    loading.value = true
    try {
      await userStore.doRegister(registerForm)
      ElMessage.success('注册成功，请登录')
      router.push('/login')
    } catch (error: any) {
      ElMessage.error(error.message || '注册失败')
    } finally {
      loading.value = false
    }
  })
}
</script>

<style lang="scss" scoped>
.register-container { min-height: 100vh; display: flex; align-items: center; justify-content: center; background: radial-gradient(ellipse at 10% 20%, #deebe3, transparent 55%), #f2f5f3; padding: 36px 18px; }
.register-box { width: min(660px, 100%); padding: 38px 44px; background: #fff; border: 1px solid #e2eae5; border-radius: 20px; box-shadow: 0 14px 50px rgb(29 62 51 / 6%); }
.register-header { margin-bottom: 28px; padding-bottom: 24px; border-bottom: 1px solid #edf1ee; .register-eyebrow { font-size: 11px; color: #81a08e; letter-spacing: 2px; } h1 { font-size: 26px; color: #28493b; margin: 14px 0 10px; } p { font-size: 12px; color: #93a096; margin: 0; } }
.register-form { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 0 22px; :deep(.el-form-item) { min-width: 0; margin-bottom: 20px; } :deep(.el-form-item__label) { font-size: 12px; } :deep(.el-form-item:last-child) { grid-column: 1 / -1; margin: 4px 0 0; } }
@media (max-width: 560px) { .register-box { padding: 28px 24px; } .register-form { grid-template-columns: 1fr; } .register-header h1 { font-size: 23px; } }
</style>
