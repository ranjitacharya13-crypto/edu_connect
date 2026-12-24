import mongoose from 'mongoose'

const teamSchema = new mongoose.Schema({
  name: { type: String, required: true, trim: true },
  branch: { type: String, required: true, trim: true },
  head: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  staff: [{ type: mongoose.Schema.Types.ObjectId, ref: 'User' }],
}, { timestamps: true, collection: 'teams' })

export default mongoose.model('Team', teamSchema)
