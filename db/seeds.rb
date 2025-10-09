puts "Cleaning up the database..."
Chatbot.destroy_all
User.destroy_all

require 'factory_bot_rails'

puts "Creating Admin user..."
admin = FactoryBot.create(:user, :admin, email: 'admin@godialog.ai')
puts "Admin created: #{admin.email}"

puts "Creating regular users..."
user1 = FactoryBot.create(:user, email: 'user1@godialog.ai')
user2 = FactoryBot.create(:user, email: 'user2@godialog.ai')
puts "Users created: #{user1.email}, #{user2.email}"

puts "Creating 3 Chatbots for #{user1.email} (User1)..."
FactoryBot.create(:chatbot, user: user1, name: 'Sales Assistant', greeting: 'Hello! I am your sales assistant.', rules: {
  "price": "Our prices range from $100 to $500, depending on the category.",
  "promotion": "We have a 10% off promotion. Use code WELCOME10!",
  "hours": "Our support is available from 9 AM to 6 PM."
})
FactoryBot.create(:chatbot, user: user1, name: 'Technical Support', greeting: 'Welcome to our technical support.', rules: {
  "defect": "Please provide the serial number and a photo of the product.",
  "refund": "The refund process takes 7 business days after return approval."
})
FactoryBot.create(:chatbot, user: user1, name: 'Knowledge Base Bot', greeting: 'Ask me anything about our company policy.', rules: {
  "policy": "Our privacy policy can be found at /privacy.",
  "data": "We handle all personal data securely and confidentially."
})

puts "Creating 3 Chatbots for #{user2.email} (User2)..."
FactoryBot.create(:chatbot, user: user2, name: 'Marketing Bot', greeting: 'Would you like to know more about our campaigns?', rules: {
  "leads": "We collect leads through dedicated forms.",
  "campaign": "Our latest campaign focuses on SEO."
})
FactoryBot.create(:chatbot, user: user2, name: 'HR Assistant', greeting: 'I am here to help with internal HR questions.', rules: {
  "vacation": "You are entitled to 20 vacation days per year.",
  "salary": "Salary payment is done on the last business day of the month."
})
FactoryBot.create(:chatbot, user: user2, name: 'Project Manager Bot', greeting: 'Need an update on any project status?', rules: {
  "status": "All projects are currently green, on track for delivery.",
  "sprint": "The current sprint ends next Friday."
})

puts "Creating Global Test Chatbot (Admin)..."
FactoryBot.create(:chatbot, user: admin, name: 'ActionCable Tester', greeting: 'I am the internal test bot. Simulate real-time action!', rules: {
  "actioncable": "Action Cable ensures real-time message delivery.",
  "vue": "This interface was built using Vue 3 and Tailwind CSS.",
  "hello": "Hello there! How can I assist you today?"
})

puts "Seeding complete. Total of #{User.count} users and #{Chatbot.count} chatbots created."
