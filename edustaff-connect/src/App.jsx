import { useEffect, useState } from 'react'
import { createPortal } from 'react-dom'
import {
  ArrowRight, BarChart3, ChevronLeft, ChevronRight, Download, Eye, EyeOff, GraduationCap, LogIn,
  Plus, Search, Settings, Trash2, UserPlus, UserRound,
} from 'lucide-react'
import { useTheme } from './context/ThemeContext'
import { useToast } from './context/ToastContext'
import Header from './components/layout/Header'
import BottomNav from './components/layout/BottomNav'
import ContactsTable from './components/contacts/ContactsTable'
import ContactFilters from './components/contacts/ContactFilters'
import CallsSection from './components/calls/CallsSection'
import ActiveCallModal from './components/calls/ActiveCallModal'
import IconButton from './components/ui/IconButton'
import StudentUpload from './components/uploads/StudentUpload'
import { activitiesApi, adminApi, authApi, callsApi, communicationsApi, contactsApi, customFieldsApi } from './services/api'
import { authenticationErrorMessage } from './services/authErrors'
import { MessageModal } from './components/contacts/CommunicationModal'
import StudentDetailsModal from './components/contacts/StudentDetailsModal'
import AssignmentModal from './components/contacts/AssignmentModal'
import DatabaseManagement from './components/admin/DatabaseManagement'
import CustomFieldManager from './components/contacts/CustomFieldManager'
import { validateTeacherDateOfBirth } from './services/ageValidation'

function FloatingOrbs() {
  return <div className="fixed inset-0 pointer-events-none overflow-hidden -z-10">
    <div className="orb orb-1" /><div className="orb orb-2" />
    <div className="orb orb-3" /><div className="orb orb-4" />
  </div>
}

const androidApkUrl = import.meta.env.VITE_ANDROID_APK_URL || '/downloads/educonnect.apk'
const androidApkManifestUrl = `${androidApkUrl}.json`
const isAndroidMobileBrowser = typeof navigator !== 'undefined'

  && /Android/i.test(navigator.userAgent)
  && /Mobile/i.test(navigator.userAgent)

function DownloadAndroidApp() {
  const [status, setStatus] = useState('checking')

  useEffect(() => {
    if (!isAndroidMobileBrowser) return undefined
    const controller = new AbortController()
    fetch(androidApkManifestUrl, { signal: controller.signal, cache: 'no-store' })
      .then(async (response) => {
        if (!response.ok) {
          setStatus('unavailable')
          return
        }
        const manifest = await response.json()
        setStatus(manifest.available === true ? 'available' : 'unavailable')
      })
      .catch(() => setStatus('unavailable'))
    return () => controller.abort()
  }, [])

  if (!isAndroidMobileBrowser) return null

  const available = status === 'available'
  return <section className="mb-6 rounded-3xl border border-blue-200/70 bg-blue-50/80 p-4 shadow-sm sm:flex sm:items-center sm:justify-between sm:gap-5 sm:p-5">
    <div className="min-w-0">
      <p className="text-xs font-black uppercase tracking-wider text-blue-700">EduConnect for Android</p>
      <h2 className="mt-1 text-lg font-black text-slate-900">Use EduConnect as an app</h2>
      <p className="mt-1 text-sm font-bold text-slate-600">Install the Android app for quick access to your online workspace.</p>
    </div>
    {available ? <a href={androidApkUrl} download="educonnect.apk" className="mt-4 inline-flex min-h-11 shrink-0 items-center justify-center gap-2 rounded-xl bg-blue-700 px-4 text-sm font-black text-white shadow-lg shadow-blue-700/20 transition hover:bg-blue-800 sm:mt-0">
      <Download size={18} /> Download Android App
    </a> : <p className="mt-4 shrink-0 text-xs font-black text-slate-500 sm:mt-0">Android download is being prepared.</p>}
  </section>
}

function AuthPage({ onAuth }) {
  const [isSignUp, setIsSignUp] = useState(false)
  const [showPassword, setShowPassword] = useState(false)
  const [form, setForm] = useState({ name: '', dateOfBirth: '', email: '', phone: '', password: '' })
  const [error, setError] = useState('')
  const [dateOfBirthError, setDateOfBirthError] = useState('')
  const [loading, setLoading] = useState(false)

  const update = (field, value) => {
    setForm((current) => ({ ...current, [field]: value }))
    setError('')
    if (field === 'dateOfBirth') setDateOfBirthError('')
  }

  async function submit(event) {
    event.preventDefault()
    if (loading) return
    setLoading(true)
    setError('')
    if (isSignUp) {
      const dateError = validateTeacherDateOfBirth(form.dateOfBirth)
      if (dateError) { setDateOfBirthError(dateError); setLoading(false); return }
    }
    try {
      const result = isSignUp ? await authApi.signup(form) : await authApi.login(form)
      onAuth(result)
    } catch (requestError) {
      setError(authenticationErrorMessage(requestError))
    } finally {
      setLoading(false)
    }
  }

  return <main className="app-shell min-h-[100dvh] flex items-center justify-center p-3 sm:p-4 relative">
    <FloatingOrbs />
    <div className="w-full max-w-md">
      <div className="text-center mb-8">
        <div className="inline-flex size-16 items-center justify-center rounded-3xl bg-blue-700 text-white shadow-2xl mb-4"><GraduationCap size={32} /></div>
        <h1 className="text-3xl font-black text-slate-950">EduStaff</h1>
        <p className="text-sm text-slate-600 font-bold mt-1">{isSignUp ? 'Create your teacher account' : 'Sign in to your workspace'}</p>
      </div>
      <DownloadAndroidApp />
      <div className="glass-panel rounded-3xl border shadow-glass p-6 sm:p-8">
        <form onSubmit={submit} className="space-y-4">
          {isSignUp && <>
            <Field label="Full name" value={form.name} onChange={(v) => update('name', v)} required />
            <div className="grid grid-cols-1 min-[380px]:grid-cols-2 gap-3">
              <div><Field label="Date of birth" type="date" value={form.dateOfBirth} onChange={(v) => update('dateOfBirth', v)} required max={new Date().toISOString().slice(0, 10)} error={dateOfBirthError} /><p className="mt-1 text-[10px] font-bold text-slate-500">Teacher accounts require age 18 or older.</p></div>
              <Field label="Phone" value={form.phone} onChange={(v) => update('phone', v)} required />
            </div>
          </>}
          <Field label="Email" type="email" value={form.email} onChange={(v) => update('email', v)} required />
          <div>
            <label className="block text-[11px] font-black uppercase tracking-wider text-slate-600 mb-1">Password</label>
            <div className="relative">
              <input type={showPassword ? 'text' : 'password'} value={form.password} onChange={(e) => update('password', e.target.value)}
                minLength={6} required className="w-full h-11 rounded-xl border border-slate-300/70 bg-white/65 px-4 pr-11 outline-none text-sm font-bold" />
              <button type="button" onClick={() => setShowPassword(!showPassword)} className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-500">
                {showPassword ? <EyeOff size={18} /> : <Eye size={18} />}
              </button>
            </div>
          </div>
          {error && <p className="rounded-xl bg-red-50 p-3 text-xs font-bold text-red-700">{error}</p>}
          <button disabled={loading} className="inline-flex w-full items-center justify-center gap-2 min-h-12 rounded-xl px-4 font-black bg-blue-700 text-white disabled:opacity-50">
            {isSignUp ? <UserPlus size={18} /> : <LogIn size={18} />}
            {loading ? 'Please wait…' : isSignUp ? 'Create Teacher Account' : 'Sign In'} <ArrowRight size={16} />
          </button>
        </form>
        <p className="mt-6 text-center text-xs font-bold text-slate-600">
          {isSignUp ? 'Already have an account?' : "Don't have an account?"}{' '}
          <button onClick={() => { setIsSignUp(!isSignUp); setError('') }} className="text-blue-700 underline">
            {isSignUp ? 'Sign In' : 'Sign Up'}
          </button>
        </p>
      </div>
    </div>
  </main>
}

function Field({ label, value, onChange, type = 'text', required = false, max, error }) {
  return <div>
    <label className="block text-[11px] font-black uppercase tracking-wider text-slate-600 mb-1">{label}</label>
    <input type={type} value={value} onChange={(e) => onChange(e.target.value)} required={required} max={max} aria-invalid={Boolean(error)} aria-describedby={error ? `${label.replace(/\s+/g, '-').toLowerCase()}-error` : undefined}
      className={`w-full h-11 rounded-xl border ${error ? 'border-red-500' : 'border-slate-300/70'} bg-white/65 px-4 outline-none text-sm font-bold`} />
    {error && <p id={`${label.replace(/\s+/g, '-').toLowerCase()}-error`} role="alert" className="mt-1 text-xs font-bold text-red-700">{error}</p>}
  </div>
}

function ProfilePanel({ user, onClose, onLogout }) {
  const permissionLabels = {
    canUploadStudents: 'Manual student entry',
    canEditContacts: 'Edit permitted contacts',
    canBulkUpload: 'CSV bulk upload',
    canAssignContacts: 'Assign students to teachers',
    canDeleteContacts: 'Delete student contacts',
    canManageUsers: 'Manage teacher accounts',
    canViewMetrics: 'View system metrics',
  }
  return <div className="fixed inset-0 z-50 flex justify-end bg-black/40" onClick={onClose}>
    <aside onClick={(e) => e.stopPropagation()} className="h-full w-full max-w-md overflow-y-auto bg-slate-50 p-4 sm:p-6 shadow-2xl">
      <div className="flex items-start justify-between">
        <div><p className="text-xs font-black uppercase text-blue-700">Account details</p><h2 className="text-2xl font-black">{user.name}</h2></div>
        <button onClick={onClose} className="text-2xl">×</button>
      </div>
      <div className="mt-6 space-y-4">
        <Info label="Account type" value={user.role === 'admin' ? 'Super Admin' : 'Teacher'} />
        <Info label="Email" value={user.email} />
        <Info label="Phone" value={user.phone || 'Not provided'} />
        <Info label="Account created" value={new Date(user.createdAt).toLocaleDateString()} />
        <div className="rounded-2xl border bg-white p-4">
          <p className="text-xs font-black uppercase text-slate-500">Permissions</p>
          <ul className="mt-3 space-y-2 text-sm font-bold">
            {Object.entries(user.permissions || {}).filter(([, enabled]) => enabled).map(([key]) =>
              <li key={key} className="flex gap-2"><span className="text-green-600">✓</span>{permissionLabels[key]}</li>)}
          </ul>
        </div>
      </div>
      <button onClick={onLogout} className="mt-6 w-full rounded-xl bg-slate-900 px-4 py-3 font-black text-white">Sign out</button>
    </aside>
  </div>
}

function Info({ label, value }) {
  return <div className="rounded-2xl border bg-white p-4"><p className="text-xs font-black uppercase text-slate-500">{label}</p><p className="mt-1 font-bold">{value}</p></div>
}

export function TeamManagement({ teachers }) {
  const [teams, setTeams] = useState([])
  const [contacts, setContacts] = useState([])
  const [teamColumns, setTeamColumns] = useState(() => { try { return JSON.parse(localStorage.getItem('edustaff_team_columns') || '[]') } catch { return [] } })
  const [addingColumn, setAddingColumn] = useState(false)
  const [newColumn, setNewColumn] = useState('')
  const [showColumnManager, setShowColumnManager] = useState(false)
  const [selectedTeacher, setSelectedTeacher] = useState(null)
  const [changingHead, setChangingHead] = useState(false)
  const [newHeadId, setNewHeadId] = useState('')
  useEffect(() => { adminApi.teams().then(setTeams).catch(() => {}) }, [])
  useEffect(() => { contactsApi.list({ page: 1, pageSize: 1000 }).then((result) => setContacts(result.contacts || [])).catch(() => {}) }, [])
  const [form, setForm] = useState({ name: '', branch: '', headId: '', staffIds: [] })

  function updateForm(key, value) { setForm((current) => ({ ...current, [key]: value })) }
  function toggleStaff(id) {
    setForm((current) => ({ ...current, staffIds: current.staffIds.includes(id) ? current.staffIds.filter((item) => item !== id) : [...current.staffIds, id] }))
  }
  async function createTeam(event) {
    event.preventDefault()
    if (!form.name.trim() || !form.branch.trim() || !form.headId) return
    try {
      const team = await adminApi.createTeam({ name: form.name, branch: form.branch, headId: form.headId, staffIds: form.staffIds })
      setTeams((current) => [team, ...current])
      setForm({ name: '', branch: '', headId: '', staffIds: [] })
    } catch (error) { window.alert(error.response?.data?.message || 'Could not create team') }
  }
  function removeTeam(id) {
    const next = teams.filter((team) => team.id !== id)
    setTeams(next)
  }
  const teacherName = (person) => person?.name || teachers.find((teacher) => teacher.id === person || teacher._id === person)?.name || 'Unknown staff'
  const assignedCount = (person) => contacts.filter((contact) => String(contact.assignedTo?._id || contact.assignedTo?.id || contact.assignedTo || '') === String(person?._id || person?.id || person)).length
  function addTeamColumn() { const name = newColumn.trim(); if (!name || teamColumns.includes(name)) return; const next = [...teamColumns, name]; setTeamColumns(next); localStorage.setItem('edustaff_team_columns', JSON.stringify(next)); setNewColumn(''); setAddingColumn(false) }
  return <section className="glass-panel rounded-3xl border p-5">
    <div className="flex flex-wrap items-start justify-between gap-3"><div><p className="text-xs font-black uppercase text-blue-700">Super Admin</p><h2 className="text-xl font-black">Create teams</h2><p className="mt-1 text-sm font-bold text-slate-500">Create a team, assign its head, and add branch staff.</p></div><UserPlus className="text-blue-700" /></div>
    <form onSubmit={createTeam} className="mt-5 grid gap-3 sm:grid-cols-2">
      <input required value={form.name} onChange={(event) => updateForm('name', event.target.value)} placeholder="Team name" className="h-11 rounded-xl border bg-white px-3 text-sm font-bold outline-none focus:border-blue-500" />
      <input required value={form.branch} onChange={(event) => updateForm('branch', event.target.value)} placeholder="Branch name" className="h-11 rounded-xl border bg-white px-3 text-sm font-bold outline-none focus:border-blue-500" />
      <select required value={form.headId} onChange={(event) => updateForm('headId', event.target.value)} className="h-11 rounded-xl border bg-white px-3 text-sm font-bold outline-none focus:border-blue-500"><option value="">Select team head</option>{teachers.map((teacher) => <option key={teacher.id} value={teacher.id}>{teacher.name}</option>)}</select>
      <div className="rounded-xl border bg-white p-3"><p className="mb-2 text-xs font-black uppercase text-slate-500">Branch staff</p><div className="grid max-h-28 gap-2 overflow-y-auto">{teachers.map((teacher) => <label key={teacher.id} className="flex items-center gap-2 text-sm font-bold"><input type="checkbox" checked={form.staffIds.includes(teacher.id)} onChange={() => toggleStaff(teacher.id)} />{teacher.name}</label>)}</div></div>
      <button className="sm:col-span-2 rounded-xl bg-blue-700 px-4 py-3 text-sm font-black text-white">Create team</button>
    </form>
    <div className="mt-5 overflow-x-auto rounded-2xl border bg-white/70"><table className="w-full min-w-[720px] text-left text-sm"><thead className="bg-blue-50 text-xs font-black uppercase text-slate-600"><tr><th className="p-3">Teacher</th><th className="p-3">Role</th><th className="p-3">Branch</th><th className="p-3">Assigned students</th><th className="p-3">Team</th>{teamColumns.map((column) => <th key={column} className="p-3">{column}</th>)}<th className="p-3"><button type="button" onClick={() => setShowColumnManager(true)} className="rounded-lg bg-blue-700 px-2 py-1 text-[10px] font-black text-white normal-case">+ Add Column</button></th></tr></thead><tbody className="divide-y">{teams.flatMap((team) => [team.head, ...(team.staff || [])].filter(Boolean).map((person, index) => <tr key={`${team.id || team._id}-${person._id || person.id}`} onClick={() => setSelectedTeacher({ person, team, isHead: index === 0 })} className="cursor-pointer hover:bg-blue-50"><td className="p-3 font-black text-blue-700 underline-offset-2 hover:underline">{person.name}</td><td className="p-3">{index === 0 ? <span className="rounded-full bg-blue-100 px-2 py-1 text-xs font-black text-blue-700">Team head</span> : <span className="rounded-full bg-slate-100 px-2 py-1 text-xs font-black text-slate-700">Staff</span>}</td><td className="p-3">{team.branch}</td><td className="p-3 font-black">{assignedCount(person)}</td><td className="p-3">{team.name}</td>{teamColumns.map((column) => <td key={column} className="p-3 text-slate-400">—</td>)}<td /></tr>))}</tbody></table>{!teams.length && <p className="p-5 text-sm font-bold text-slate-500">No teams created yet.</p>}</div>
    {selectedTeacher && <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/55 p-4"><div className="w-full max-w-lg rounded-3xl border bg-slate-50 p-5 shadow-2xl"><div className="flex items-start justify-between"><div><p className="text-xs font-black uppercase text-blue-700">{selectedTeacher.isHead ? 'Team head' : 'Assigned staff'}</p><h2 className="text-xl font-black">{selectedTeacher.person.name}</h2><p className="text-sm font-bold text-slate-500">{selectedTeacher.team.name} · {selectedTeacher.team.branch}</p></div><button type="button" onClick={() => setSelectedTeacher(null)} className="text-xl">×</button></div><div className="mt-4 rounded-2xl border bg-white p-4"><p className="text-xs font-black uppercase text-slate-500">Assigned teachers</p><p className="mt-2 text-sm font-bold">Head: {teacherName(selectedTeacher.team.head)}</p><p className="mt-1 text-sm font-bold text-slate-500">Staff: {selectedTeacher.team.staff?.map((person) => person.name).join(', ') || 'No staff assigned'}</p></div><div className="mt-3 rounded-2xl border bg-white p-4"><p className="text-xs font-black uppercase text-slate-500">Change team head</p>{changingHead ? <div className="mt-2 flex gap-2"><select value={newHeadId} onChange={(event) => setNewHeadId(event.target.value)} className="h-10 flex-1 rounded-xl border px-2 text-sm font-bold"><option value="">Select teacher</option>{teachers.map((teacher) => <option key={teacher.id} value={teacher.id}>{teacher.name}</option>)}</select><button type="button" onClick={async () => { if (!newHeadId) return; const staffIds = [selectedTeacher.team.head?._id, ...(selectedTeacher.team.staff || []).map((person) => person._id)].filter(Boolean).filter((id) => id !== newHeadId); await adminApi.updateTeam(selectedTeacher.team._id || selectedTeacher.team.id, { name: selectedTeacher.team.name, branch: selectedTeacher.team.branch, headId: newHeadId, staffIds }); const refreshed = await adminApi.teams(); setTeams(refreshed); setSelectedTeacher(null) }} className="rounded-xl bg-blue-700 px-3 text-xs font-black text-white">Save</button></div> : <button type="button" onClick={() => setChangingHead(true)} className="mt-2 rounded-xl border border-blue-200 px-3 py-2 text-xs font-black text-blue-700">Change team head</button>}</div><div className="mt-3 rounded-2xl border bg-white p-4"><p className="text-xs font-black uppercase text-slate-500">Assigned students ({assignedCount(selectedTeacher.person)})</p><div className="mt-3 max-h-56 space-y-2 overflow-y-auto">{contacts.filter((contact) => String(contact.assignedTo?._id || contact.assignedTo?.id || contact.assignedTo || '') === String(selectedTeacher.person._id || selectedTeacher.person.id)).map((contact) => <div key={contact._id || contact.id} className="rounded-xl bg-slate-50 p-3"><p className="font-black">{contact.name || contact.studentName}</p><p className="text-xs font-bold text-slate-500">{contact.phone || contact.parentGuardianPhone || 'No phone'}</p></div>)}{assignedCount(selectedTeacher.person) === 0 && <p className="text-sm font-bold text-slate-500">No students assigned yet.</p>}</div></div><button type="button" onClick={() => setSelectedTeacher(null)} className="mt-4 w-full rounded-xl bg-blue-700 px-4 py-3 font-black text-white">Close</button></div></div>}
    {showColumnManager && <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/55 p-4"><div className="w-full max-w-lg rounded-3xl border bg-slate-50 p-5 shadow-2xl"><div className="flex items-start justify-between"><div><h2 className="text-xl font-black">Team columns</h2><p className="text-xs font-bold text-slate-500">Manage reusable team fields</p></div><button type="button" onClick={() => setShowColumnManager(false)} className="text-xl">×</button></div><div className="mt-4 space-y-2">{teamColumns.map((column) => <div key={column} className="flex items-center justify-between rounded-xl border bg-white p-3"><span className="font-black">{column}</span><button type="button" onClick={() => { const next = teamColumns.filter((item) => item !== column); setTeamColumns(next); localStorage.setItem('edustaff_team_columns', JSON.stringify(next)) }} className="rounded-lg bg-red-600 px-3 py-2 text-xs font-black text-white">Remove</button></div>)}</div><div className="mt-4 grid gap-3"><label className="text-xs font-black uppercase text-slate-600">Label<input value={newColumn} onChange={(event) => setNewColumn(event.target.value)} placeholder="e.g. Supervisor" className="mt-1 h-11 w-full rounded-xl border bg-white px-3 text-sm font-bold" /></label><label className="text-xs font-black uppercase text-slate-600">Field ID<input value={newColumn.toLowerCase().replace(/[^a-z0-9]+/g, '_')} readOnly className="mt-1 h-11 w-full rounded-xl border bg-slate-100 px-3 text-sm font-bold" /></label><label className="text-xs font-black uppercase text-slate-600">Type<select className="mt-1 h-11 w-full rounded-xl border bg-white px-3 text-sm font-bold"><option>Short text</option><option>Dropdown</option><option>Number</option></select></label></div><div className="mt-5 flex justify-end gap-2"><button type="button" onClick={() => setShowColumnManager(false)} className="rounded-xl px-4 py-3 font-black text-slate-600">Cancel</button><button type="button" onClick={addTeamColumn} className="rounded-xl bg-blue-700 px-4 py-3 font-black text-white">Save column</button></div></div></div>}
    <div className="mt-5 grid gap-3">{teams.map((team) => <article key={team.id || team._id} className="rounded-2xl border bg-white/70 p-4"><div className="flex items-start justify-between gap-3"><div><h3 className="font-black">{team.name}</h3><p className="text-sm font-bold text-slate-500">{team.branch} · Head: {teacherName(team.head || team.headId)}</p><p className="mt-2 text-xs font-bold text-slate-500">Staff: {team.staff?.length ? team.staff.map(teacherName).join(', ') : 'No additional staff'}</p></div><button type="button" onClick={() => removeTeam(team.id || team._id)} className="rounded-lg bg-red-600 px-3 py-2 text-xs font-black text-white">Remove</button></div></article>)}</div>
  </section>
}

function AssignedTeacherSection({ user }) {
  const [teams, setTeams] = useState([])
  useEffect(() => { adminApi.teams().then(setTeams).catch(() => {}) }, [])
  const team = teams[0]
  return <section className="glass-panel rounded-3xl border p-5">
    <p className="text-xs font-black uppercase text-blue-700">Assigned teacher</p>
    <h2 className="mt-1 text-xl font-black">{user.name || user.username}</h2>
    {team ? <div className="mt-4 grid gap-3 sm:grid-cols-2"><div className="rounded-2xl border bg-white/70 p-4"><p className="text-xs font-black uppercase text-slate-500">Team</p><p className="mt-1 font-black">{team.name}</p></div><div className="rounded-2xl border bg-white/70 p-4"><p className="text-xs font-black uppercase text-slate-500">Branch</p><p className="mt-1 font-black">{team.branch}</p></div><div className="rounded-2xl border bg-white/70 p-4 sm:col-span-2"><p className="text-xs font-black uppercase text-slate-500">Team head and staff</p><p className="mt-1 font-bold">Head: {team.head?.name || 'Not assigned'}</p><p className="mt-1 text-sm font-bold text-slate-500">Staff: {team.staff?.map((person) => person.name).join(', ') || 'No staff assigned'}</p></div></div> : <p className="mt-4 text-sm font-bold text-slate-500">No team has been assigned yet.</p>}
  </section>
}

function AdminPanel({ metrics, teachers, onDeleteTeacher }) {
  return <div className="space-y-6">
    <div className="grid gap-4 sm:grid-cols-2">
      <Metric label="Registered teachers" value={metrics.teacherCount ?? '—'} />
      <Metric label="Student contacts" value={metrics.contactCount ?? '—'} />
    </div>
    <div className="glass-panel rounded-3xl border p-5">
      <h2 className="text-xl font-black">Teacher accounts</h2>
      <div className="mt-4 space-y-3">
        {teachers.map((teacher) => <div key={teacher.id} className="flex min-w-0 items-center justify-between gap-3 rounded-xl border bg-white/65 p-3">
          <div className="min-w-0"><p className="truncate font-black">{teacher.name}</p><p className="truncate text-xs text-slate-500">{teacher.email}</p></div>
          <button onClick={() => onDeleteTeacher(teacher)} title="Delete teacher" className="grid size-10 shrink-0 place-items-center rounded-lg bg-red-600 p-2 text-white"><Trash2 size={16} /></button>
        </div>)}
        {!teachers.length && <p className="text-sm text-slate-500">No teacher accounts yet.</p>}
      </div>
    </div>
    <TeamManagement teachers={teachers} />
    <DatabaseManagement />
  </div>
}

function Metric({ label, value }) {
  return <div className="glass-panel rounded-3xl border p-5"><BarChart3 className="text-blue-700" /><p className="mt-3 text-3xl font-black">{value}</p><p className="text-sm font-bold text-slate-500">{label}</p></div>
}

function Placeholder({ icon: Icon, title }) {
  return <div className="py-20 text-center"><Icon className="mx-auto text-slate-400" size={42} /><h2 className="mt-3 text-2xl font-black">{title}</h2></div>
}
function Dashboard({ user, onLogout }) {
  const { theme } = useTheme()
  const { showToast } = useToast()
  const [activeTab, setActiveTab] = useState('Contacts')
  const [contacts, setContacts] = useState([])
  const [teachers, setTeachers] = useState([])
  const [teachersLoading, setTeachersLoading] = useState(false)
  const [teachersError, setTeachersError] = useState('')
  const [calls, setCalls] = useState([])
  const [callSummary, setCallSummary] = useState({})
  const [callsLoading, setCallsLoading] = useState(true)
  const [metrics, setMetrics] = useState({})
  const [filters, setFilters] = useState({ search: '', admissionType: '', department: '', assignedTo: '', page: 1, pageSize: 20 })
  const [query, setQuery] = useState('')
  const [totalContacts, setTotalContacts] = useState(0)
  const [totalPages, setTotalPages] = useState(1)
  const [contactsLoading, setContactsLoading] = useState(true)
  const [contactsError, setContactsError] = useState('')
  const [selectedIds, setSelectedIds] = useState(new Set())
  const [showUpload, setShowUpload] = useState(false)
  const [showProfile, setShowProfile] = useState(false)
  const [activeCall, setActiveCall] = useState(null)
  const [callingId, setCallingId] = useState(null)
  const [busyCallId, setBusyCallId] = useState(null)
  const [messageContact, setMessageContact] = useState(null)
  const [history, setHistory] = useState([])
  const [detailsContact, setDetailsContact] = useState(null)
  const [detailsLoading, setDetailsLoading] = useState(false)
  const [detailsError, setDetailsError] = useState('')
  const [showAssignment, setShowAssignment] = useState(false)
  const [assignmentSaving, setAssignmentSaving] = useState(false)
  const [customFields, setCustomFields] = useState([])
  const [showCustomFields, setShowCustomFields] = useState(false)

  useEffect(() => {
    if (!showUpload) return undefined
    const previousOverflow = document.body.style.overflow
    const handleKeyDown = (event) => {
      if (event.key === 'Escape') setShowUpload(false)
    }
    document.body.style.overflow = 'hidden'
    window.addEventListener('keydown', handleKeyDown)
    return () => {
      document.body.style.overflow = previousOverflow
      window.removeEventListener('keydown', handleKeyDown)
    }
  }, [showUpload])

  const loadContacts = async (params = filters) => {
    setContactsLoading(true); setContactsError('')
    try { const data = await contactsApi.list(params); setContacts(data.contacts || []); setTotalContacts(data.total || 0); setTotalPages(data.totalPages || 1) }
    catch (error) { setContactsError(error.response?.data?.message || error.message || 'Could not load contacts'); throw error }
    finally { setContactsLoading(false) }
  }
  const loadCalls = async () => {
    const data = await callsApi.list()
    setCalls(data.calls || [])
    setCallSummary(data.summary || {})
  }
  const loadAdmin = async () => {
    if (user.role !== 'admin') return
    setTeachersLoading(true); setTeachersError('')
    try {
      const [metricData, teacherData] = await Promise.all([adminApi.metrics(), adminApi.teachers()])
      setMetrics(metricData); setTeachers(teacherData)
    } catch (error) {
      setTeachersError(error.response?.data?.message || 'Could not load teachers')
      throw error
    } finally { setTeachersLoading(false) }
  }

  useEffect(() => { loadContacts().catch(() => showToast('Could not load contacts')) }, [])
  useEffect(() => {
    loadCalls().catch(() => showToast('Could not load call history')).finally(() => setCallsLoading(false))
  }, [])
  useEffect(() => { loadAdmin().catch(() => showToast('Could not load admin data')) }, [user.role])
  useEffect(() => { customFieldsApi.list(user.role === 'admin').then(setCustomFields).catch(() => showToast('Could not load student columns')) }, [user.role])

  async function saveCustomField(id, data) {
    const current = customFields.find((field) => field._id === id)
    const saved = id
      ? current?.state === 'archived' && data.state === 'active'
        ? await customFieldsApi.restore(id)
        : await customFieldsApi.update(id, data)
      : await customFieldsApi.create(data)
    setCustomFields((current) => id ? current.map((field) => field._id === id ? saved : field) : [...current, saved])
    await loadContacts()
    showToast(id ? 'Student column updated' : 'Student column created')
  }

  const visibleContacts = contacts.filter((contact) => `${contact.student?.name || ''} ${contact.name || ''}`.toLowerCase().includes(query.toLowerCase())).map((contact) => ({ ...contact, tone: 'blue' }))

  function applyFilters(next) { const updated = { ...filters, ...next, page: 1 }; setFilters(updated); setSelectedIds(new Set()); loadContacts(updated).catch(() => showToast('Could not load contacts')) }
  function goToPage(page) { const updated = { ...filters, page }; setFilters(updated); loadContacts(updated).catch(() => showToast('Could not load contacts')) }
  function toggleSelected(id) { setSelectedIds((current) => { const next = new Set(current); if (next.has(id)) next.delete(id); else next.add(id); return next }) }
  function togglePage(checked) { setSelectedIds((current) => { const next = new Set(current); visibleContacts.forEach((contact) => checked ? next.add(String(contact._id)) : next.delete(String(contact._id))); return next }) }
  function clearSelection() { setSelectedIds(new Set()) }
  async function exportContacts(ids = []) { try { const blob = await contactsApi.exportCsv({ ...filters, ...(ids.length ? { ids: ids.join(',') } : {}) }); const url = URL.createObjectURL(blob); const link = document.createElement('a'); link.href = url; link.download = ids.length ? 'educonnect-selected-students.csv' : 'educonnect-filtered-students.csv'; link.click(); URL.revokeObjectURL(url); showToast('Export downloaded') } catch (error) { showToast(error.response?.data?.message || 'Could not export students') } }

  async function saveAssignment(contact, teacherId) {
    await adminApi.assignContact(contact._id, teacherId || null)
    await loadContacts()
    if (detailsContact?._id === contact._id) setDetailsContact((current) => ({ ...current, assignedTo: teachers.find((teacher) => teacher.id === teacherId) || null }))
    showToast(teacherId ? 'Student assigned' : 'Student unassigned')
  }
  async function bulkAssign(teacherId) {
    const result = await adminApi.assignContacts([...selectedIds], teacherId)
    await loadContacts()
    showToast(`${result.modified ?? result.matched} student${(result.modified ?? result.matched) === 1 ? '' : 's'} assigned`)
  }
  async function removeContact(contact) {
    if (!window.confirm(`Delete ${contact.student?.name}?`)) return
    await contactsApi.remove(contact._id); await Promise.all([loadContacts(), loadAdmin()])
  }
  async function removeTeacher(teacher) {
    if (!window.confirm(`Delete teacher ${teacher.name}?`)) return
    await adminApi.deleteTeacher(teacher.id); await Promise.all([loadContacts(), loadAdmin()])
  }

  /** Pressing Call logs the attempt straight away, then opens the dialer. */
  async function startCall(contact) {
    setCallingId(contact._id)
    try {
      const communication = await communicationsApi.startCall(contact._id)
      const call = await callsApi.start(contact._id)
      await loadCalls()
      setActiveCall(call)
      showToast(`Calling ${call.studentName || contact.name}…`)

      const number = communication.dialNumber
      if (number) window.location.href = `tel:${number}`
    } catch (error) {
      showToast(error.response?.data?.message || 'Could not start the call')
    } finally {
      setCallingId(null)
    }
  }

  async function openStudentDetails(contact) {
    setDetailsContact(contact); setDetailsLoading(true); setDetailsError('')
    try { setHistory(await communicationsApi.history(contact._id)) } catch (error) { setDetailsError(error.response?.data?.message || 'Could not load communication history') } finally { setDetailsLoading(false) }
  }

  async function addStudentNote(summary, interest = '') {
    await activitiesApi.create({ contactId: detailsContact._id, summary, interest, type: 'note' })
    setHistory(await communicationsApi.history(detailsContact._id))
    showToast('Note saved')
  }

  async function sendMessage(message) {
    const record = await communicationsApi.sendSms(messageContact._id, message, crypto.randomUUID())
    showToast(record.status === 'queued' ? 'Message queued' : `Message ${record.status}`)
  }

  function openNativeMessage(contact) {
    const number = (contact.phone || '').replace(/[\s().-]/g, '')
    if (!/^\+?[1-9]\d{7,14}$/.test(number)) {
      showToast('A valid guardian phone number is required')
      return
    }
    try {
      // This opens a compose screen only; the user still reviews and sends it.
      // A regular web app cannot force Android to show a chooser.
      window.location.assign(`sms:${encodeURI(number)}`)
    } catch {
      showToast('No compatible messaging app could be opened')
    }
  }

  /** Record whether the student attended, missed the call, etc. */
  async function resolveCall(call, status, durationSeconds) {
    setBusyCallId(call._id)
    try {
      const updated = await callsApi.setStatus(call._id, status, { durationSeconds })
      await loadCalls()
      showToast(status === 'attended' ? 'Call marked as attended' : `Call marked as ${status.replace('-', ' ')}`)
      return updated
    } finally {
      setBusyCallId(null)
    }
  }

  /** Notes always belong to a call, so they show up in that call's history. */
  async function addCallNote(call, summary, interest) {
    await callsApi.addNote(call._id, summary, interest)
    await loadCalls()
    showToast('Note added to call')
  }

  async function setCallNoteInterest(call, note, interest) {
    setBusyCallId(call._id)
    try {
      await callsApi.setNoteInterest(call._id, note._id, interest)
      await loadCalls()
      showToast(`Note marked ${interest === 'interested' ? 'Interested' : 'Not interested'}`)
    } finally {
      setBusyCallId(null)
    }
  }

  async function removeCall(call) {
    if (!window.confirm(`Delete this call record for ${call.studentName || call.contactName}?`)) return
    await callsApi.remove(call._id)
    await loadCalls()
    showToast('Call record deleted')
  }

  let content
  if (activeTab === 'Contacts') content = <>
    <div className="mb-6 flex min-w-0 flex-col gap-3 sm:flex-row">
      <label className="flex min-w-0 w-full flex-1 items-center gap-2 rounded-2xl border bg-white/65 px-4"><Search size={18} className="shrink-0" /><input value={query} onChange={(e) => setQuery(e.target.value)} placeholder="Search students…" className="h-11 min-w-0 w-full bg-transparent outline-none font-bold" /></label>
      <IconButton onClick={() => setShowUpload(true)} className="w-full shrink-0 bg-blue-700 text-white px-4 sm:w-auto"><Plus size={16} /> Add Student</IconButton>
    </div>
    <ContactFilters value={filters} fields={customFields} teachers={teachers} isAdmin={user.role === 'admin'} total={totalContacts} onApply={applyFilters} />
    {selectedIds.size > 0 && <div className="mb-4 flex flex-wrap items-center gap-2 rounded-2xl border border-blue-200 bg-blue-50 p-3"><p className="mr-auto text-sm font-black text-blue-900">{selectedIds.size} students selected</p>{user.role === 'admin' && <button onClick={() => setShowAssignment(true)} className="inline-flex min-h-10 items-center gap-2 rounded-xl bg-blue-700 px-3 text-xs font-black text-white"><UserRound size={14} /> Assign Teacher</button>}<button onClick={() => exportContacts([...selectedIds])} className="inline-flex min-h-10 items-center gap-2 rounded-xl border border-blue-200 bg-white px-3 text-xs font-black text-slate-700"><Download size={14} /> Export selected</button><button onClick={clearSelection} className="rounded-xl border border-blue-200 bg-white px-3 py-2 text-xs font-black text-slate-700">Clear selection</button></div>}
    {contactsError && <div className="mb-4 rounded-2xl border border-red-200 bg-red-50 p-4 text-sm font-bold text-red-700">{contactsError}<button onClick={() => loadContacts().catch(() => {})} className="ml-3 underline">Retry</button></div>}
    {contactsLoading ? <div className="glass-panel rounded-3xl border p-12 text-center text-sm font-bold text-slate-500">Loading students...</div> : <ContactsTable contacts={visibleContacts} fields={customFields} selectedIds={selectedIds} onToggle={toggleSelected} onTogglePage={togglePage} user={user} onDelete={removeContact} onCall={startCall} onMessage={setMessageContact} onStudentDetails={openStudentDetails} callingId={callingId} onManageFields={() => setShowCustomFields(true)} />}
    <div className="mt-4 flex flex-wrap items-center justify-between gap-3"><button onClick={() => exportContacts()} className="inline-flex min-h-10 items-center gap-2 rounded-xl border border-slate-300 bg-white/70 px-3 text-xs font-black text-slate-700"><Download size={14} /> Export filtered</button><div className="flex items-center gap-2"><span className="text-xs font-bold text-slate-500">Page {filters.page} of {totalPages}</span><button disabled={filters.page <= 1} onClick={() => goToPage(filters.page - 1)} className="grid size-10 place-items-center rounded-xl border bg-white disabled:opacity-40" aria-label="Previous page"><ChevronLeft size={16} /></button><button disabled={filters.page >= totalPages} onClick={() => goToPage(filters.page + 1)} className="grid size-10 place-items-center rounded-xl border bg-white disabled:opacity-40" aria-label="Next page"><ChevronRight size={16} /></button></div></div>
  </>
  else if (activeTab === 'Upload') content = <StudentUpload user={user} customFields={customFields} onSuccess={(kind) => { if (kind === 'teacher') { loadAdmin().catch(() => {}); showToast('Teacher accounts updated') } else { loadContacts(); showToast('Student added') } }} />
  else if (activeTab === 'Settings' && user.role === 'admin') content = <AdminPanel metrics={metrics} teachers={teachers} onDeleteTeacher={removeTeacher} />
  else if (activeTab === 'Teams' && user.role === 'admin') content = <TeamManagement teachers={teachers} />
  else if (activeTab === 'Settings') content = <AssignedTeacherSection user={user} />
  else if (activeTab === 'Calls') content = <CallsSection calls={calls} summary={callSummary} user={user}
    onSetStatus={resolveCall} onAddNote={addCallNote} onSetNoteInterest={setCallNoteInterest} onDelete={removeCall} busyId={busyCallId} loading={callsLoading} />
  else content = <Placeholder icon={Settings} title={activeTab} />

  const subtitle = {
    Contacts: 'Call a student and the attempt is tracked automatically.',
    Calls: 'Every call, its outcome and the notes recorded against it.',
    Upload: 'Add students one at a time or import a CSV.',
    Settings: 'Manage teacher accounts and review system metrics.',
  }[activeTab]

  return <main data-theme={theme} className="app-shell min-h-[100dvh] min-w-0 overflow-x-hidden text-slate-900 relative">
    <FloatingOrbs />
    <Header activeTab={activeTab} onTabChange={setActiveTab} user={user} onProfile={() => setShowProfile(true)} />
    <section className="page-content mx-auto min-w-0 max-w-7xl px-3 py-5 sm:px-6 sm:py-6 lg:px-8">
      <p className="text-xs font-black uppercase text-blue-700">{activeTab}</p>
      <h1 className="text-3xl font-black">{activeTab === 'Settings' && user.role === 'admin' ? 'Administration' : activeTab}</h1>
      {subtitle && <p className="mb-6 mt-1 text-sm font-bold text-slate-500">{subtitle}</p>}
      {content}
    </section>
    <BottomNav activeTab={activeTab} onTabChange={setActiveTab} user={user} />
    {showUpload && createPortal(<div className="student-upload-overlay fixed inset-0 z-[45] flex items-start justify-center overflow-y-auto bg-slate-950/55 p-3 sm:items-center sm:p-4" onMouseDown={(event) => { if (event.target === event.currentTarget) setShowUpload(false) }}>
      <StudentUpload isModal user={user} customFields={customFields} onCancel={() => setShowUpload(false)} onSuccess={(kind) => { setShowUpload(false); if (kind === 'teacher') loadAdmin().catch(() => {}); else loadContacts(); }} />
    </div>, document.body)}
    {showProfile && <ProfilePanel user={user} onClose={() => setShowProfile(false)} onLogout={onLogout} />}
    {activeCall && <ActiveCallModal
      call={activeCall}
      onResolve={resolveCall}
      onAddNote={addCallNote}
      onClose={() => setActiveCall(null)}
      onViewHistory={() => { setActiveCall(null); setActiveTab('Calls') }}
    />}
    {messageContact && <MessageModal contact={messageContact} onSend={sendMessage} onNativeMessage={openNativeMessage} onClose={() => setMessageContact(null)} />}
    {detailsContact && <StudentDetailsModal contact={detailsContact} records={history} loading={detailsLoading} error={detailsError} onRetry={() => openStudentDetails(detailsContact)} onAddNote={addStudentNote} teachers={teachers} teachersLoading={teachersLoading} teachersError={teachersError} onRetryTeachers={() => loadAdmin().catch(() => {})} canAssign={user.role === 'admin'} assignmentSaving={assignmentSaving} onAssign={async (teacherId) => { setAssignmentSaving(true); try { await saveAssignment(detailsContact, teacherId) } finally { setAssignmentSaving(false) } }} onClose={() => setDetailsContact(null)} />}
    {showAssignment && <AssignmentModal count={selectedIds.size} teachers={teachers} onConfirm={bulkAssign} onClose={() => setShowAssignment(false)} />}
    {showCustomFields && <CustomFieldManager fields={customFields} onSave={saveCustomField} onClose={() => setShowCustomFields(false)} />}
  </main>
}

export default function App() {
  const [user, setUser] = useState(null)
  const [checking, setChecking] = useState(Boolean(localStorage.getItem('edustaff_token')))

  useEffect(() => {
    if (!checking) return
    authApi.me().then(setUser).catch(() => { localStorage.removeItem('edustaff_token'); setUser(null) }).finally(() => setChecking(false))
  }, [])

  useEffect(() => {
    const handleSessionExpired = () => {
      localStorage.removeItem('edustaff_token')
      setUser(null)
      setChecking(false)
    }
    window.addEventListener('edustaff:session-expired', handleSessionExpired)
    return () => window.removeEventListener('edustaff:session-expired', handleSessionExpired)
  }, [])

  function authenticated({ token, user: account }) {
    localStorage.setItem('edustaff_token', token)
    setUser(account)
  }
  async function logout() {
    try { await authApi.logout() } catch { /* local logout still succeeds */ }
    localStorage.removeItem('edustaff_token'); setUser(null)
  }

  if (checking) return <div className="app-shell min-h-screen grid place-items-center font-black">Loading account…</div>
  return user ? <Dashboard user={user} onLogout={logout} /> : <AuthPage onAuth={authenticated} />
}
