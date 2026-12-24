import express from 'express'
import mongoose from 'mongoose'
import { authenticate, requireAdmin, User } from '../auth.js'
import Team from '../models/Team.js'
import Contact from '../models/Contact.js'

const router = express.Router()
router.use(authenticate)
const validTeacher = async (id) => mongoose.isValidObjectId(id) && await User.exists({ _id: id, role: 'teacher' })

function serialize(team) {
  return { id: team._id, name: team.name, branch: team.branch, head: team.head, staff: team.staff, createdAt: team.createdAt }
}

router.get('/', async (req, res) => {
  const query = req.user.role === 'admin' ? {} : { $or: [{ head: req.user._id }, { staff: req.user._id }] }
  const teams = await Team.find(query).populate('head', 'name email').populate('staff', 'name email').sort({ createdAt: -1 })
  res.json(teams.map(serialize))
})

router.post('/', requireAdmin, async (req, res) => {
  const { name, branch, headId, staffIds = [] } = req.body || {}
  if (!name?.trim() || !branch?.trim() || !(await validTeacher(headId))) return res.status(400).json({ message: 'Team name, branch, and a valid team head are required' })
  const ids = [...new Set([headId, ...staffIds])]
  if (ids.some((id) => !mongoose.isValidObjectId(id))) return res.status(400).json({ message: 'Invalid staff account' })
  const count = await User.countDocuments({ _id: { $in: ids }, role: 'teacher' })
  if (count !== ids.length) return res.status(400).json({ message: 'All staff must be valid teacher accounts' })
  const team = await Team.create({ name, branch, head: headId, staff: ids.filter((id) => id !== headId) })
  res.status(201).json(serialize(await team.populate(['head', 'staff'])))
})

router.patch('/:id', requireAdmin, async (req, res) => {
  const { name, branch, headId, staffIds = [] } = req.body || {}
  if (!mongoose.isValidObjectId(req.params.id) || !(await validTeacher(headId))) return res.status(400).json({ message: 'Valid team and team head are required' })
  const ids = [...new Set([headId, ...staffIds])]
  const count = await User.countDocuments({ _id: { $in: ids }, role: 'teacher' })
  if (count !== ids.length) return res.status(400).json({ message: 'All staff must be valid teacher accounts' })
  const team = await Team.findByIdAndUpdate(req.params.id, { name, branch, head: headId, staff: ids.filter((id) => id !== headId) }, { new: true, runValidators: true }).populate(['head', 'staff'])
  if (!team) return res.status(404).json({ message: 'Team not found' })
  res.json(serialize(team))
})

router.patch('/:id/assign', async (req, res) => {
  if (!mongoose.isValidObjectId(req.params.id)) return res.status(400).json({ message: 'Invalid team' })
  const team = await Team.findById(req.params.id)
  if (!team) return res.status(404).json({ message: 'Team not found' })
  if (req.user.role !== 'admin' && String(team.head) !== String(req.user._id)) return res.status(403).json({ message: 'Only the Super Admin or team head can assign students' })
  const contactIds = [...new Set(Array.isArray(req.body?.contactIds) ? req.body.contactIds : [])]
  const teacherId = req.body?.teacherId || team.head
  if (!contactIds.length || !contactIds.every((id) => mongoose.isValidObjectId(id))) return res.status(400).json({ message: 'Valid students are required' })
  if (String(teacherId) !== String(team.head) && !team.staff.some((id) => String(id) === String(teacherId))) return res.status(400).json({ message: 'Student must be assigned to this team head or staff member' })
  const result = await Contact.updateMany({ _id: { $in: contactIds } }, { $set: { assignedTo: teacherId } })
  res.json({ requested: contactIds.length, modified: result.modifiedCount ?? result.nModified ?? 0, teacherId, teamId: team._id })
})

export default router
