<template>
  <el-button type="primary" link @click="open">导入名单编排</el-button>
  <el-dialog v-model="visible" title="导入名单并编排对阵" width="min(850px, 94vw)" append-to-body destroy-on-close
    :close-on-click-modal="!busy" :close-on-press-escape="!busy" :show-close="!busy">
    <el-alert type="info" :closable="false" show-icon class="mb-10"
      title="按名单顺序两两配对，再依次分配至本轮已有赛程。确认后保存为待发布对阵。"
      description="模板包含本轮已审核或晋级人员；可调整行顺序，须保留完整名单且数量为偶数。团队项目每队一行，填写队长学号。" />
    <el-form label-position="top">
      <el-form-item label="本轮赛程">
        <el-select v-model="scheduleId" :disabled="busy" placeholder="选择本轮赛程" @change="resetPreview">
          <el-option v-for="slot in slots" :key="slot.id" :value="slot.id"
            :label="[slot.scheduleName, slot.matchDate, slot.startTime, slot.location].filter(Boolean).join(' · ')" />
        </el-select>
      </el-form-item>
      <el-form-item label="参赛名单（xlsx / xls，最多5MB、512行）">
        <div class="import-controls">
          <el-button :disabled="!scheduleId || busy" @click="downloadTemplate">下载本轮名单模板</el-button>
          <input type="file" accept=".xlsx,.xls" :disabled="busy" aria-label="选择参赛名单" @change="chooseFile" />
          <el-button type="primary" :disabled="!file || !scheduleId || busy" @click="preview">校验并预览</el-button>
        </div>
      </el-form-item>
    </el-form>
    <el-alert v-if="error" :title="error" type="error" :closable="false" show-icon class="mb-10" />
    <template v-if="pairs.length">
      <p>共 {{ pairs.length * 2 }} 名参赛者或队伍，生成 {{ pairs.length }} 组对阵。</p>
      <el-table :data="pairs" max-height="320" border>
        <el-table-column type="index" label="组" width="50" />
        <el-table-column prop="first" label="参赛方一" min-width="125" />
        <el-table-column prop="second" label="参赛方二" min-width="125" />
        <el-table-column prop="schedule" label="场次" min-width="110" />
        <el-table-column prop="time" label="时间" min-width="165" />
        <el-table-column prop="location" label="场地" min-width="110" />
      </el-table>
    </template>
    <template #footer>
      <el-button :disabled="busy" @click="visible = false">取消</el-button>
      <el-button type="primary" :disabled="!pairs.length" :loading="busy" @click="confirmImport">确认生成对阵</el-button>
    </template>
  </el-dialog>
</template>

<script setup lang="ts">
import { ref } from 'vue'
import { ElMessage } from 'element-plus'
import service, { get, post } from '@/utils/request'

const props = defineProps<{ eventId: number; sportItemId: number; roundNo: number }>()
const emit = defineEmits<{ imported: [] }>()
type Pair = { first: string; second: string; schedule: string; time: string; location: string }
type Slot = { id: number; roundNo?: number; status: number; matchesPublished?: boolean; scheduleName: string; matchDate: string; startTime: string; location: string }
const visible = ref(false)
const busy = ref(false)
const error = ref('')
const slots = ref<Slot[]>([])
const scheduleId = ref<number>()
const file = ref<File>()
const pairs = ref<Pair[]>([])

function resetPreview() { pairs.value = []; error.value = '' }
async function open() {
  resetPreview()
  file.value = undefined
  scheduleId.value = undefined
  slots.value = []
  visible.value = true
  busy.value = true
  try {
    const { data } = await get<{ records: Slot[] }>('/schedules', {
      eventId: props.eventId, sportItemId: props.sportItemId, size: 100
    })
    slots.value = data.records.filter(slot => (slot.roundNo ?? 1) === props.roundNo && slot.status === 1 && !slot.matchesPublished)
    scheduleId.value = slots.value[0]?.id
    if (!scheduleId.value) error.value = '本轮没有可编排赛程，请先安排赛程。'
  } catch (e) { error.value = message(e) }
  finally { busy.value = false }
}
function chooseFile(event: Event) {
  resetPreview()
  file.value = (event.target as HTMLInputElement).files?.[0]
  if (file.value && file.value.size > 5 * 1024 * 1024) {
    error.value = '文件不能超过5MB'
    file.value = undefined
  }
}
async function downloadTemplate() {
  busy.value = true
  error.value = ''
  try {
    const res = await service.get('/matches/import-template', { params: { scheduleId: scheduleId.value }, responseType: 'blob' })
    const blob = res.data as Blob
    if (blob.type.includes('json')) throw new Error(JSON.parse(await blob.text()).message)
    const url = URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url; link.download = `第${props.roundNo}轮参赛名单.xlsx`; link.click()
    URL.revokeObjectURL(url)
  } catch (e) { error.value = message(e) }
  finally { busy.value = false }
}
function payload() {
  const body = new FormData()
  body.append('file', file.value!)
  body.append('scheduleId', String(scheduleId.value))
  return body
}
async function preview() {
  busy.value = true
  resetPreview()
  try {
    pairs.value = (await post<Pair[]>('/matches/import/preview', payload(), { headers: { 'Content-Type': 'multipart/form-data' } })).data
  } catch (e) { error.value = message(e) }
  finally { busy.value = false }
}
async function confirmImport() {
  if (busy.value || !pairs.value.length) return
  busy.value = true
  error.value = ''
  try {
    const { data } = await post<number>('/matches/import', payload(), { headers: { 'Content-Type': 'multipart/form-data' } })
    ElMessage.success(`已生成${data}组对阵，请检查后发布本轮`)
    visible.value = false
    emit('imported')
  } catch (e) { error.value = message(e); pairs.value = [] }
  finally { busy.value = false }
}
function message(e: unknown) { return e instanceof Error ? e.message : '操作失败，请重试' }
</script>

<style scoped>
.import-controls { display: flex; flex-wrap: wrap; align-items: center; gap: 12px; }
.import-controls input { max-width: 100%; color: #526c62; }
</style>
