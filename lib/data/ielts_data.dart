// ============================================================
// Fahim App — IELTS Data (Reading Passages + Listening Questions)
// Location: lib/data/ielts_data.dart
// ============================================================

class IeltsPassage {
  final String title;
  final String topic;
  final String passage;
  final List<IeltsQuestion> questions;

  const IeltsPassage({
    required this.title,
    required this.topic,
    required this.passage,
    required this.questions,
  });
}

class IeltsQuestion {
  final int id;
  final String questionText;
  final String type; // 'mcq', 'true_false_ng', 'fill_blank'
  final List<String>? options;
  final String correctAnswer;
  final String explanation;
  final String difficulty; // 'medium', 'hard'

  const IeltsQuestion({
    required this.id,
    required this.questionText,
    required this.type,
    this.options,
    required this.correctAnswer,
    required this.explanation,
    this.difficulty = 'medium',
  });
}

class IeltsListeningQuestion {
  final int id;
  final int section; // 1-4
  final String questionText;
  final String type;
  final List<String>? options;
  final String correctAnswer;
  final String explanation;
  final String difficulty;
  final String? audioHint;

  const IeltsListeningQuestion({
    required this.id,
    required this.section,
    required this.questionText,
    required this.type,
    this.options,
    required this.correctAnswer,
    required this.explanation,
    this.difficulty = 'medium',
    this.audioHint,
  });
}

// ════════════════════════════════════════════════════════════
// PASSAGE 1: Technology & Modern Life
// ════════════════════════════════════════════════════════════

const passage1 = IeltsPassage(
  title: 'The Digital Revolution and Its Impact on Society',
  topic: 'Technology',
  passage: '''
The digital revolution has fundamentally transformed the way human beings interact, work, and perceive the world around them. Over the past three decades, technological advancements have accelerated at an unprecedented pace, reshaping industries, economies, and social structures in ways that were previously unimaginable.

The proliferation of smartphones and mobile devices has been one of the most significant developments of the twenty-first century. According to recent statistics, approximately 6.8 billion people worldwide now own a smartphone, representing roughly 85 percent of the global population. This widespread adoption has created a society that is perpetually connected, with individuals having instant access to vast repositories of information, communication tools, and digital services at their fingertips.

The impact of this connectivity on the workplace has been particularly profound. The traditional concept of a nine-to-five office job has been increasingly challenged by remote working arrangements, freelance economies, and digital nomadism. A comprehensive study conducted by Stanford University found that remote workers demonstrated a 13 percent increase in productivity compared to their office-based counterparts, while simultaneously reporting higher levels of job satisfaction. However, critics argue that the blurring of boundaries between professional and personal life has contributed to rising levels of burnout and mental health concerns among the working population.

Artificial intelligence represents another transformative force that is reshaping multiple sectors simultaneously. In healthcare, AI-powered diagnostic tools have demonstrated accuracy rates that rival or exceed those of experienced physicians in detecting certain conditions, including some forms of cancer, diabetic retinopathy, and cardiovascular abnormalities. The integration of machine learning algorithms into medical practice has the potential to revolutionize patient care, particularly in underserved regions where access to specialist physicians is limited.

In the field of education, technology has democratized access to knowledge in unprecedented ways. Massive Open Online Courses, commonly known as MOOCs, have enabled millions of learners across the globe to access high-quality educational content from prestigious universities without the constraints of geographical location or financial barriers. The COVID-19 pandemic further accelerated the adoption of digital learning platforms, with institutions worldwide transitioning to online delivery models virtually overnight.

Nevertheless, the digital revolution has also engendered significant concerns regarding privacy, security, and the ethical implications of emerging technologies. The harvesting of personal data by technology corporations has raised fundamental questions about individual autonomy and the commodification of human behavior. Cybersecurity threats continue to evolve in sophistication, with ransomware attacks, data breaches, and state-sponsored cyber operations posing significant risks to individuals, organizations, and national security infrastructure.

The environmental impact of digital technology presents a paradox that demands careful consideration. While technology has enabled more efficient resource management, reduced the need for physical travel through video conferencing, and facilitated the development of renewable energy solutions, the digital infrastructure itself carries a substantial environmental footprint. Data centers alone consume approximately 1 to 2 percent of global electricity, and the manufacturing and disposal of electronic devices contribute significantly to environmental degradation through the extraction of rare earth minerals and the generation of electronic waste.

Looking ahead, the convergence of artificial intelligence, quantum computing, biotechnology, and the Internet of Things promises to usher in a new era of technological capability that will further transform human civilization. The challenge facing policymakers, technologists, and society at large is to harness these innovations in a manner that maximizes benefits while mitigating the associated risks and ensuring that the fruits of technological progress are distributed equitably across all segments of the global population.
''',
  questions: [
    IeltsQuestion(id: 1, questionText: 'Approximately 85% of the world\'s population currently owns a smartphone.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The passage states "approximately 6.8 billion people worldwide now own a smartphone, representing roughly 85 percent of the global population."'),
    IeltsQuestion(id: 2, questionText: 'The Stanford study found that remote workers were 20% more productive than office workers.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'False', explanation: 'The passage states a 13 percent increase, not 20 percent.'),
    IeltsQuestion(id: 3, questionText: 'AI diagnostic tools have completely replaced human physicians in hospitals.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'False', explanation: 'The passage says AI tools "rival or exceed" physicians in detecting "certain conditions," not that they have replaced doctors.'),
    IeltsQuestion(id: 4, questionText: 'MOOCs were first developed by universities in the United States.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'Not Given', explanation: 'The passage discusses MOOCs but does not mention where they were first developed.', difficulty: 'hard'),
    IeltsQuestion(id: 5, questionText: 'Data centers consume between 1 and 2 percent of the world\'s electricity.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The passage directly states "Data centers alone consume approximately 1 to 2 percent of global electricity."'),
    IeltsQuestion(id: 6, questionText: 'According to the passage, what is one negative consequence of constant digital connectivity in the workplace?', type: 'mcq', options: ['A) Decreased access to information', 'B) Rising levels of burnout and mental health concerns', 'C) Reduced opportunities for freelance work', 'D) Lower productivity among remote workers'], correctAnswer: 'B', explanation: 'The passage mentions "the blurring of boundaries between professional and personal life has contributed to rising levels of burnout and mental health concerns."'),
    IeltsQuestion(id: 7, questionText: 'The passage suggests that AI in healthcare could be particularly beneficial for:', type: 'mcq', options: ['A) Wealthy urban hospitals', 'B) Pharmaceutical companies', 'C) Underserved regions with limited access to specialists', 'D) Medical research laboratories only'], correctAnswer: 'C', explanation: 'The passage states AI has potential "particularly in underserved regions where access to specialist physicians is limited."'),
    IeltsQuestion(id: 8, questionText: 'What does the author describe as a "paradox" regarding technology and the environment?', type: 'mcq', options: ['A) Technology helps the environment but also harms it', 'B) Only developing countries are affected by e-waste', 'C) Renewable energy is too expensive to develop', 'D) Video conferencing increases carbon emissions'], correctAnswer: 'A', explanation: 'The passage describes the paradox: technology enables efficiency and renewable energy but also has a substantial environmental footprint.', difficulty: 'hard'),
    IeltsQuestion(id: 9, questionText: 'The author\'s tone regarding the digital revolution is best described as:', type: 'mcq', options: ['A) Entirely optimistic', 'B) Deeply pessimistic', 'C) Balanced and analytical', 'D) Indifferent and detached'], correctAnswer: 'C', explanation: 'The author presents both benefits and concerns, analyzing the topic from multiple perspectives.', difficulty: 'hard'),
    IeltsQuestion(id: 10, questionText: 'Which of the following is NOT mentioned as a cybersecurity threat?', type: 'mcq', options: ['A) Ransomware attacks', 'B) Data breaches', 'C) Identity theft through social media', 'D) State-sponsored cyber operations'], correctAnswer: 'C', explanation: 'The passage mentions ransomware, data breaches, and state-sponsored operations but not identity theft through social media specifically.', difficulty: 'hard'),
    IeltsQuestion(id: 11, questionText: 'The COVID-19 pandemic accelerated the adoption of _____ learning platforms.', type: 'fill_blank', correctAnswer: 'digital', explanation: 'The passage states "The COVID-19 pandemic further accelerated the adoption of digital learning platforms."'),
    IeltsQuestion(id: 12, questionText: 'The harvesting of personal data has raised questions about individual autonomy and the _____ of human behavior.', type: 'fill_blank', correctAnswer: 'commodification', explanation: 'The passage uses the phrase "the commodification of human behavior."', difficulty: 'hard'),
    IeltsQuestion(id: 13, questionText: 'Electronic waste is partly caused by the extraction of _____ minerals.', type: 'fill_blank', correctAnswer: 'rare earth', explanation: 'The passage mentions "the extraction of rare earth minerals."'),
    IeltsQuestion(id: 14, questionText: 'Four technologies expected to converge are AI, quantum computing, biotechnology, and the _____.', type: 'fill_blank', correctAnswer: 'Internet of Things', explanation: 'The passage lists "artificial intelligence, quantum computing, biotechnology, and the Internet of Things."'),
    IeltsQuestion(id: 15, questionText: 'The challenge is to ensure technological progress is distributed _____ across all segments of the population.', type: 'fill_blank', correctAnswer: 'equitably', explanation: 'The passage ends with ensuring benefits "are distributed equitably across all segments."', difficulty: 'hard'),
  ],
);

// ════════════════════════════════════════════════════════════
// PASSAGE 2: Education Systems and Reform
// ════════════════════════════════════════════════════════════

const passage2 = IeltsPassage(
  title: 'Rethinking Education: From Traditional Classrooms to Future-Ready Learning',
  topic: 'Education',
  passage: '''
The global education landscape is undergoing a period of unprecedented transformation, driven by rapidly evolving societal needs, technological innovation, and a growing recognition that traditional pedagogical approaches may no longer adequately prepare students for the complexities of the modern world. This shift has prompted educators, policymakers, and researchers to fundamentally reconsider the purpose, structure, and delivery of education at all levels.

Historically, education systems in most countries were designed around an industrial model that prioritized standardization, rote memorization, and the efficient transmission of a fixed body of knowledge from teacher to student. This model, which emerged during the nineteenth century, served its purpose in an era when the primary function of schooling was to produce literate, disciplined workers capable of performing repetitive tasks in factories and offices. However, as economies have transitioned from manufacturing-based to knowledge-based structures, the skills required for success have shifted dramatically toward critical thinking, creativity, collaboration, and adaptability.

Finland's education system is frequently cited as a model of progressive reform. Finnish schools eliminated standardized testing for students under the age of sixteen, reduced homework assignments significantly, and extended recess periods to allow for more unstructured play and social interaction. Despite these seemingly radical departures from conventional educational practice, Finnish students consistently rank among the highest performers on international assessments such as the Programme for International Student Assessment. Researchers attribute this success to several factors, including the high status of the teaching profession in Finnish society, the rigorous training required to become a teacher, and the emphasis on student well-being and intrinsic motivation rather than external competition.

Singapore represents an alternative approach that has achieved equally impressive results through different means. The Singaporean system maintains a strong emphasis on academic rigor and assessment but has increasingly incorporated elements of creativity, critical thinking, and values-based education into its curriculum. The nation's "Teach Less, Learn More" initiative, launched in 2005, encouraged teachers to reduce content coverage in favor of deeper engagement with core concepts, fostering analytical skills and independent thought among students.

The integration of technology into education has created both opportunities and challenges. Adaptive learning platforms that use artificial intelligence to customize instruction based on individual student performance have shown promising results in mathematics and language learning. A meta-analysis of 76 studies found that blended learning approaches, combining online and face-to-face instruction, produced moderately positive effects on student achievement compared to purely traditional methods. However, concerns persist regarding screen time, the digital divide between affluent and disadvantaged communities, and the potential for technology to serve as a distraction rather than an educational tool.

The concept of social-emotional learning has gained significant traction in recent years, reflecting a broader understanding that academic achievement alone is insufficient for preparing students to lead fulfilling and productive lives. Programs that explicitly teach skills such as emotional regulation, empathy, conflict resolution, and responsible decision-making have been shown to improve not only students' social behavior and emotional well-being but also their academic performance. A landmark study involving over 270,000 students demonstrated that social-emotional learning interventions were associated with an 11 percentile point gain in academic achievement.

Vocational education and apprenticeship programs have experienced a renaissance in many countries as recognition grows that university education is not the only pathway to a successful career. Germany's dual education system, which combines classroom instruction with structured workplace training, has long been regarded as a gold standard for vocational preparation. Approximately 60 percent of German school leavers enter the dual system, gaining practical skills and professional qualifications that facilitate smooth transitions into the labor market.

The future of education will likely be characterized by increased personalization, greater flexibility in learning pathways, and a more holistic approach to student development that values social and emotional competencies alongside academic knowledge. As automation and artificial intelligence continue to reshape the employment landscape, the ability to learn continuously, adapt to new circumstances, and collaborate effectively with both humans and machines will become increasingly essential. Education systems that recognize and respond to these imperatives will be best positioned to prepare the next generation for the challenges and opportunities that lie ahead.
''',
  questions: [
    IeltsQuestion(id: 16, questionText: 'The industrial model of education was established in the twentieth century.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'False', explanation: 'The passage states this model "emerged during the nineteenth century."'),
    IeltsQuestion(id: 17, questionText: 'Finnish students are no longer required to take any exams at school.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'False', explanation: 'Finland eliminated standardized testing for students under sixteen, not all exams.', difficulty: 'hard'),
    IeltsQuestion(id: 18, questionText: 'Singapore launched its "Teach Less, Learn More" initiative in 2005.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The passage directly states the initiative was "launched in 2005."'),
    IeltsQuestion(id: 19, questionText: 'All studies agree that technology in education produces positive results.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'False', explanation: 'The passage mentions concerns about screen time, digital divide, and distraction.'),
    IeltsQuestion(id: 20, questionText: 'Social-emotional learning programs are more popular in Asia than in Europe.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'Not Given', explanation: 'The passage does not compare the popularity of SEL across specific regions.', difficulty: 'hard'),
    IeltsQuestion(id: 21, questionText: 'Approximately 60% of German school leavers join the dual education system.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The passage states "Approximately 60 percent of German school leavers enter the dual system."'),
    IeltsQuestion(id: 22, questionText: 'According to the passage, the traditional education model was primarily designed to:', type: 'mcq', options: ['A) Encourage creative thinking and innovation', 'B) Produce literate workers for factories and offices', 'C) Prepare students for knowledge-based economies', 'D) Develop strong social-emotional skills'], correctAnswer: 'B', explanation: 'The passage states the model was to "produce literate, disciplined workers capable of performing repetitive tasks in factories and offices."'),
    IeltsQuestion(id: 23, questionText: 'Finland\'s educational success is attributed to all of the following EXCEPT:', type: 'mcq', options: ['A) High status of teachers in society', 'B) Rigorous teacher training programs', 'C) Intensive standardized testing programs', 'D) Emphasis on student well-being'], correctAnswer: 'C', explanation: 'Finland eliminated standardized testing; this was NOT a factor in their success.', difficulty: 'hard'),
    IeltsQuestion(id: 24, questionText: 'The meta-analysis of blended learning involved:', type: 'mcq', options: ['A) 76 studies', 'B) 270,000 students', 'C) 60 percent of students', 'D) 16 countries'], correctAnswer: 'A', explanation: 'The passage references "A meta-analysis of 76 studies."'),
    IeltsQuestion(id: 25, questionText: 'Social-emotional learning interventions resulted in approximately what gain in academic achievement?', type: 'mcq', options: ['A) 5 percentile points', 'B) 11 percentile points', 'C) 13 percentile points', 'D) 20 percentile points'], correctAnswer: 'B', explanation: 'The passage states "an 11 percentile point gain in academic achievement."'),
    IeltsQuestion(id: 26, questionText: 'The passage suggests that future education systems will need to prioritize:', type: 'mcq', options: ['A) Standardized testing and fixed curricula', 'B) Continuous learning, adaptability, and collaboration', 'C) Exclusive focus on STEM subjects', 'D) Reducing the role of technology in classrooms'], correctAnswer: 'B', explanation: 'The passage concludes that continuous learning, adapting, and collaboration "will become increasingly essential."', difficulty: 'hard'),
    IeltsQuestion(id: 27, questionText: 'The German dual education system is described as:', type: 'mcq', options: ['A) An outdated model that needs reform', 'B) A gold standard for vocational preparation', 'C) Only suitable for engineering students', 'D) A system that has been abandoned recently'], correctAnswer: 'B', explanation: 'The passage describes it as "a gold standard for vocational preparation."'),
    IeltsQuestion(id: 28, questionText: 'Modern economies require skills like critical thinking, creativity, collaboration, and _____.', type: 'fill_blank', correctAnswer: 'adaptability', explanation: 'The passage lists "critical thinking, creativity, collaboration, and adaptability."'),
    IeltsQuestion(id: 29, questionText: 'The study on social-emotional learning involved over _____ students.', type: 'fill_blank', correctAnswer: '270,000', explanation: 'The passage states "A landmark study involving over 270,000 students."'),
    IeltsQuestion(id: 30, questionText: 'Adaptive learning platforms use _____ to customize instruction based on student performance.', type: 'fill_blank', correctAnswer: 'artificial intelligence', explanation: 'The passage mentions platforms "that use artificial intelligence to customize instruction."'),
  ],
);

// ════════════════════════════════════════════════════════════
// PASSAGE 3: Computers, Children & Development
// ════════════════════════════════════════════════════════════

const passage3 = IeltsPassage(
  title: 'Children in the Digital Age: Navigating the Complex Relationship Between Technology and Development',
  topic: 'Computers & Children',
  passage: '''
The relationship between children and digital technology has become one of the most intensely debated topics in contemporary discourse on child development, education, and public health. As children are introduced to screens at increasingly early ages, parents, educators, and health professionals grapple with fundamental questions about how this exposure shapes cognitive development, social skills, physical health, and emotional well-being.

Current research indicates that children in developed nations spend an average of seven hours per day engaged with screens, a figure that has increased dramatically over the past decade. This includes time spent watching television, playing video games, browsing the internet, and interacting with social media platforms. The American Academy of Pediatrics has established guidelines recommending no screen time for children under 18 months, with the exception of video chatting, and limited, high-quality programming for children between 18 and 24 months. For children aged two to five, the recommended maximum is one hour per day of high-quality content.

The effects of screen exposure on cognitive development remain a subject of considerable scientific debate. Some studies have demonstrated that certain types of interactive digital media can enhance specific cognitive abilities, including spatial reasoning, problem-solving skills, and information processing speed. Educational applications designed with sound pedagogical principles have shown positive effects on early literacy and numeracy development, particularly when adult guidance accompanies their use. However, a growing body of evidence suggests that excessive screen time during early childhood may be associated with delays in language development, reduced attention spans, and difficulties with executive functioning.

The impact on social development presents an equally complex picture. Proponents of digital technology argue that platforms such as social media and multiplayer games provide valuable opportunities for children to develop communication skills, form friendships, and engage with diverse perspectives. For children with social anxiety, autism spectrum disorders, or physical disabilities, online interactions may serve as an important bridge to social connection that might otherwise be difficult to achieve. Conversely, research has established links between heavy social media use among adolescents and increased rates of depression, anxiety, loneliness, and poor body image, particularly among girls.

Cyberbullying has emerged as a significant concern in the digital landscape. Unlike traditional bullying, which is typically confined to specific physical locations and time periods, cyberbullying can occur at any time and follows victims into the supposed safety of their homes. Studies indicate that approximately 37 percent of students between the ages of 12 and 17 have experienced cyberbullying, with consequences ranging from academic decline and social withdrawal to severe psychological distress and, in extreme cases, self-harm. The anonymity afforded by digital platforms can embolden perpetrators and complicate efforts to address and prevent such behavior.

The physical health implications of excessive screen time are well documented. Prolonged sedentary behavior associated with screen use contributes to rising rates of childhood obesity, with the World Health Organization reporting that the number of overweight children under five has increased to approximately 39 million globally. Additionally, extended exposure to screens has been linked to disrupted sleep patterns, as the blue light emitted by devices suppresses melatonin production and interferes with circadian rhythms. Vision problems, including myopia, have also shown a marked increase among children in recent decades, a trend that researchers partially attribute to prolonged close-range screen viewing and reduced time spent outdoors.

The concept of digital literacy has gained prominence as educators and parents recognize that simply restricting screen time is insufficient. Instead, the focus has shifted toward equipping children with the skills to navigate the digital world safely and critically. Digital literacy encompasses the ability to evaluate online information for accuracy and bias, understand privacy settings and data security, recognize and respond to inappropriate content, and use technology as a tool for creative expression and meaningful communication rather than passive consumption.

Several countries have implemented policy responses to address concerns about children's digital exposure. France banned smartphones in schools for students up to the age of 15, while China imposed strict regulations limiting online gaming for minors to three hours per week. Australia has explored age verification requirements for social media platforms. These policy interventions reflect a growing consensus that individual family decisions alone are insufficient to address the systemic challenges posed by children's immersion in digital environments.

The path forward requires a balanced approach that acknowledges both the potential benefits and genuine risks of children's engagement with technology. This necessitates collaboration among parents, educators, technology companies, health professionals, and policymakers to create digital environments that are developmentally appropriate, educationally enriching, and safeguarded against exploitation and harm. The goal should not be to eliminate children's access to technology but rather to ensure that their digital experiences contribute positively to their overall development and well-being.
''',
  questions: [
    IeltsQuestion(id: 31, questionText: 'Children in developed countries spend an average of seven hours daily on screens.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The passage states "children in developed nations spend an average of seven hours per day engaged with screens."'),
    IeltsQuestion(id: 32, questionText: 'The American Academy of Pediatrics recommends no screen time at all for children under 2 years old.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'False', explanation: 'The recommendation is no screen time under 18 months (with video chatting exception), and limited time for 18-24 months.', difficulty: 'hard'),
    IeltsQuestion(id: 33, questionText: 'Boys are more affected by social media-related depression than girls.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'False', explanation: 'The passage states negative effects are found "particularly among girls."'),
    IeltsQuestion(id: 34, questionText: 'About 37% of students aged 12-17 have experienced cyberbullying.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The passage states "approximately 37 percent of students between the ages of 12 and 17 have experienced cyberbullying."'),
    IeltsQuestion(id: 35, questionText: 'Japan has implemented the strictest regulations on children\'s screen time globally.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'Not Given', explanation: 'The passage mentions France, China, and Australia but does not mention Japan.', difficulty: 'hard'),
    IeltsQuestion(id: 36, questionText: 'The number of overweight children under five has reached approximately 39 million worldwide.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The passage states WHO reports "approximately 39 million globally."'),
    IeltsQuestion(id: 37, questionText: 'According to the passage, which group might particularly benefit from online social interactions?', type: 'mcq', options: ['A) Children with high academic achievement', 'B) Children with social anxiety or physical disabilities', 'C) Children from affluent families', 'D) Children who are already socially active'], correctAnswer: 'B', explanation: 'The passage mentions "children with social anxiety, autism spectrum disorders, or physical disabilities."'),
    IeltsQuestion(id: 38, questionText: 'Blue light from screens affects children\'s sleep by:', type: 'mcq', options: ['A) Increasing melatonin production', 'B) Suppressing melatonin production', 'C) Having no effect on sleep hormones', 'D) Only affecting children under five'], correctAnswer: 'B', explanation: 'The passage states blue light "suppresses melatonin production and interferes with circadian rhythms."'),
    IeltsQuestion(id: 39, questionText: 'China\'s regulations limit online gaming for minors to:', type: 'mcq', options: ['A) One hour per day', 'B) Two hours per week', 'C) Three hours per week', 'D) Five hours per week'], correctAnswer: 'C', explanation: 'The passage states China "limiting online gaming for minors to three hours per week."'),
    IeltsQuestion(id: 40, questionText: 'What key difference does the passage identify between cyberbullying and traditional bullying?', type: 'mcq', options: ['A) Cyberbullying only affects older children', 'B) Traditional bullying is more harmful psychologically', 'C) Cyberbullying can occur at any time and location', 'D) Traditional bullying is no longer a problem'], correctAnswer: 'C', explanation: 'The passage states cyberbullying "can occur at any time and follows victims into the supposed safety of their homes."'),
    IeltsQuestion(id: 41, questionText: 'Digital literacy includes all of the following EXCEPT:', type: 'mcq', options: ['A) Evaluating online information for accuracy', 'B) Understanding privacy settings', 'C) Achieving high scores on digital assessments', 'D) Using technology for creative expression'], correctAnswer: 'C', explanation: 'The passage lists evaluating info, privacy, recognizing inappropriate content, and creative use — not digital assessment scores.', difficulty: 'hard'),
    IeltsQuestion(id: 42, questionText: 'The author\'s conclusion about children and technology is that:', type: 'mcq', options: ['A) Technology should be completely banned for children', 'B) Only educational technology should be permitted', 'C) A balanced approach recognizing both benefits and risks is needed', 'D) Parents alone should decide on technology use'], correctAnswer: 'C', explanation: 'The passage concludes with a call for "a balanced approach that acknowledges both the potential benefits and genuine risks."', difficulty: 'hard'),
    IeltsQuestion(id: 43, questionText: 'France banned smartphones in schools for students up to age _____.', type: 'fill_blank', correctAnswer: '15', explanation: 'The passage states "France banned smartphones in schools for students up to the age of 15."'),
    IeltsQuestion(id: 44, questionText: 'Increased myopia among children is partly attributed to reduced time spent _____.', type: 'fill_blank', correctAnswer: 'outdoors', explanation: 'The passage mentions "reduced time spent outdoors" as a contributing factor.'),
    IeltsQuestion(id: 45, questionText: 'The goal should not be to _____ children\'s access to technology.', type: 'fill_blank', correctAnswer: 'eliminate', explanation: 'The passage concludes "The goal should not be to eliminate children\'s access to technology."'),
  ],
);

const allIeltsPassages = [passage1, passage2, passage3];

// ════════════════════════════════════════════════════════════
// IELTS LISTENING QUESTIONS (60 Questions, 4 Sections)
// ════════════════════════════════════════════════════════════

const ieltsListeningQuestions = <IeltsListeningQuestion>[
  // ── Section 1: Everyday Conversation — Library (Q1-15) ──
  IeltsListeningQuestion(id: 1, section: 1, questionText: 'What time does the library open on weekdays?', type: 'mcq', options: ['A) 7:00 AM', 'B) 8:00 AM', 'C) 9:00 AM', 'D) 10:00 AM'], correctAnswer: 'B', explanation: 'The speaker mentions the library opens at 8:00 AM on weekdays.', audioHint: 'Listen for the opening hours.'),
  IeltsListeningQuestion(id: 2, section: 1, questionText: 'How much is the monthly membership fee?', type: 'mcq', options: ['A) \$15', 'B) \$20', 'C) \$25', 'D) \$30'], correctAnswer: 'C', explanation: 'The monthly fee is stated as \$25.'),
  IeltsListeningQuestion(id: 3, section: 1, questionText: 'The maximum borrowing period for books is _____ weeks.', type: 'fill_blank', correctAnswer: '3', explanation: 'The librarian states a three-week borrowing period.'),
  IeltsListeningQuestion(id: 4, section: 1, questionText: 'The visitor needs to bring a photo ID and a _____.', type: 'fill_blank', correctAnswer: 'utility bill', explanation: 'A photo ID and utility bill are required for registration.'),
  IeltsListeningQuestion(id: 5, section: 1, questionText: 'Late return fees are charged per day.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The speaker confirms daily late fees.'),
  IeltsListeningQuestion(id: 6, section: 1, questionText: 'The children\'s section is on which floor?', type: 'mcq', options: ['A) Ground floor', 'B) First floor', 'C) Second floor', 'D) Basement'], correctAnswer: 'A', explanation: 'The children\'s section is on the ground floor.'),
  IeltsListeningQuestion(id: 7, section: 1, questionText: 'Members can borrow up to _____ books at a time.', type: 'fill_blank', correctAnswer: '6', explanation: 'The limit is six books at one time.'),
  IeltsListeningQuestion(id: 8, section: 1, questionText: 'The study rooms can be booked online.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The librarian mentions online booking.'),
  IeltsListeningQuestion(id: 9, section: 1, questionText: 'The library organizes a reading club every _____.', type: 'fill_blank', correctAnswer: 'Saturday', explanation: 'The reading club meets every Saturday.'),
  IeltsListeningQuestion(id: 10, section: 1, questionText: 'What is the penalty for losing a borrowed book?', type: 'mcq', options: ['A) Pay the book price', 'B) \$50 fine', 'C) Replace the book', 'D) Both A and C'], correctAnswer: 'D', explanation: 'Members must either pay the book price or replace it.'),
  IeltsListeningQuestion(id: 11, section: 1, questionText: 'The WiFi password is available at the reception desk.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The speaker directs to the reception for WiFi access.'),
  IeltsListeningQuestion(id: 12, section: 1, questionText: 'Printing costs _____ cents per page.', type: 'fill_blank', correctAnswer: '10', explanation: 'Printing is 10 cents per page.'),
  IeltsListeningQuestion(id: 13, section: 1, questionText: 'The library is closed on:', type: 'mcq', options: ['A) Sundays', 'B) Mondays', 'C) Public holidays only', 'D) Sundays and public holidays'], correctAnswer: 'D', explanation: 'The library closes on Sundays and public holidays.'),
  IeltsListeningQuestion(id: 14, section: 1, questionText: 'Audiobooks are available through the library\'s _____.', type: 'fill_blank', correctAnswer: 'mobile app', explanation: 'Audiobooks via the mobile app.'),
  IeltsListeningQuestion(id: 15, section: 1, questionText: 'The library offers free computer training sessions.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'Free computer training is mentioned.'),

  // ── Section 2: Monologue — Campus Tour (Q16-30) ──
  IeltsListeningQuestion(id: 16, section: 2, questionText: 'The university campus was established in:', type: 'mcq', options: ['A) 1920', 'B) 1935', 'C) 1948', 'D) 1952'], correctAnswer: 'C', explanation: 'The campus was established in 1948.'),
  IeltsListeningQuestion(id: 17, section: 2, questionText: 'The main library holds over _____ books.', type: 'fill_blank', correctAnswer: '500,000', explanation: 'Over 500,000 books.'),
  IeltsListeningQuestion(id: 18, section: 2, questionText: 'The sports center includes an Olympic-sized swimming pool.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'The Olympic-sized pool is mentioned.'),
  IeltsListeningQuestion(id: 19, section: 2, questionText: 'How many faculties does the university have?', type: 'mcq', options: ['A) 8', 'B) 10', 'C) 12', 'D) 15'], correctAnswer: 'C', explanation: 'The guide mentions 12 faculties.'),
  IeltsListeningQuestion(id: 20, section: 2, questionText: 'The student counseling center is located in the _____ building.', type: 'fill_blank', correctAnswer: 'welfare', explanation: 'Counseling is in the welfare building.'),
  IeltsListeningQuestion(id: 21, section: 2, questionText: 'International students make up what percentage of the student body?', type: 'mcq', options: ['A) 15%', 'B) 22%', 'C) 30%', 'D) 35%'], correctAnswer: 'B', explanation: 'International students represent 22%.'),
  IeltsListeningQuestion(id: 22, section: 2, questionText: 'Campus accommodation is guaranteed for all first-year students.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'First-year accommodation guarantee confirmed.'),
  IeltsListeningQuestion(id: 23, section: 2, questionText: 'The campus has _____ cafeterias serving different cuisines.', type: 'fill_blank', correctAnswer: '5', explanation: 'Five cafeterias.'),
  IeltsListeningQuestion(id: 24, section: 2, questionText: 'The nearest train station is how far from campus?', type: 'mcq', options: ['A) 5-minute walk', 'B) 10-minute walk', 'C) 15-minute bus ride', 'D) 20-minute bus ride'], correctAnswer: 'B', explanation: '10-minute walk.'),
  IeltsListeningQuestion(id: 25, section: 2, questionText: 'The university offers over _____ student clubs and societies.', type: 'fill_blank', correctAnswer: '150', explanation: 'Over 150 clubs.'),
  IeltsListeningQuestion(id: 26, section: 2, questionText: 'The medical center on campus provides free consultations for students.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'Free medical consultations confirmed.'),
  IeltsListeningQuestion(id: 27, section: 2, questionText: 'The IT help desk operates:', type: 'mcq', options: ['A) Weekdays only', 'B) 24/7', 'C) Monday to Saturday', 'D) During semester only'], correctAnswer: 'B', explanation: 'IT help desk runs 24/7.'),
  IeltsListeningQuestion(id: 28, section: 2, questionText: 'The campus uses _____ energy to power 40% of its buildings.', type: 'fill_blank', correctAnswer: 'solar', explanation: 'Solar energy powers 40%.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 29, section: 2, questionText: 'Parking permits cost _____ per semester.', type: 'fill_blank', correctAnswer: '\$200', explanation: '\$200 per semester.'),
  IeltsListeningQuestion(id: 30, section: 2, questionText: 'The campus has a dedicated cycling lane network.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'Cycling lanes confirmed.'),

  // ── Section 3: Academic Discussion — Research Project (Q31-45) ──
  IeltsListeningQuestion(id: 31, section: 3, questionText: 'The research project focuses on the effects of _____ on learning outcomes.', type: 'fill_blank', correctAnswer: 'sleep deprivation', explanation: 'Project on sleep deprivation and learning.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 32, section: 3, questionText: 'How many participants were included in the study?', type: 'mcq', options: ['A) 50', 'B) 100', 'C) 150', 'D) 200'], correctAnswer: 'C', explanation: '150 participants.'),
  IeltsListeningQuestion(id: 33, section: 3, questionText: 'The control group slept for _____ hours each night.', type: 'fill_blank', correctAnswer: '8', explanation: 'Control group: 8 hours sleep.'),
  IeltsListeningQuestion(id: 34, section: 3, questionText: 'The experiment lasted for:', type: 'mcq', options: ['A) 2 weeks', 'B) 4 weeks', 'C) 6 weeks', 'D) 8 weeks'], correctAnswer: 'C', explanation: '6 weeks.'),
  IeltsListeningQuestion(id: 35, section: 3, questionText: 'The professor suggests using a _____ approach for data analysis.', type: 'fill_blank', correctAnswer: 'mixed methods', explanation: 'Mixed methods recommended.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 36, section: 3, questionText: 'The students collected data through questionnaires and cognitive tests.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'Both methods used.'),
  IeltsListeningQuestion(id: 37, section: 3, questionText: 'The preliminary results showed a _____ percent decline in memory recall.', type: 'fill_blank', correctAnswer: '23', explanation: '23% decline.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 38, section: 3, questionText: 'Which subject area showed the least impact from sleep deprivation?', type: 'mcq', options: ['A) Mathematics', 'B) Language', 'C) Physical education', 'D) Science'], correctAnswer: 'C', explanation: 'Physical education least affected.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 39, section: 3, questionText: 'The deadline for the final report is _____.', type: 'fill_blank', correctAnswer: 'March 15th', explanation: 'Deadline: March 15th.'),
  IeltsListeningQuestion(id: 40, section: 3, questionText: 'The professor recommends presenting findings at the spring conference.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'True', explanation: 'Conference presentation encouraged.'),
  IeltsListeningQuestion(id: 41, section: 3, questionText: 'The students need to submit an ethics approval before continuing.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'Not Given', explanation: 'Ethics approval not discussed.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 42, section: 3, questionText: 'What software will they use for statistical analysis?', type: 'mcq', options: ['A) Excel', 'B) SPSS', 'C) R Studio', 'D) Stata'], correctAnswer: 'B', explanation: 'SPSS chosen.'),
  IeltsListeningQuestion(id: 43, section: 3, questionText: 'The literature review should include at least _____ peer-reviewed sources.', type: 'fill_blank', correctAnswer: '30', explanation: 'Minimum 30 sources.'),
  IeltsListeningQuestion(id: 44, section: 3, questionText: 'The students plan to use _____ as their primary sampling method.', type: 'fill_blank', correctAnswer: 'stratified random', explanation: 'Stratified random sampling.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 45, section: 3, questionText: 'The professor warns that correlation does not imply _____.', type: 'fill_blank', correctAnswer: 'causation', explanation: 'Correlation ≠ causation.'),

  // ── Section 4: Academic Lecture — Decision-Making (Q46-60) ──
  IeltsListeningQuestion(id: 46, section: 4, questionText: 'The lecture is about the psychology of _____.', type: 'fill_blank', correctAnswer: 'decision-making', explanation: 'Lecture on decision-making psychology.'),
  IeltsListeningQuestion(id: 47, section: 4, questionText: 'Kahneman\'s theory identifies how many systems of thinking?', type: 'mcq', options: ['A) 1', 'B) 2', 'C) 3', 'D) 4'], correctAnswer: 'B', explanation: 'Two systems: System 1 (fast) and System 2 (slow).'),
  IeltsListeningQuestion(id: 48, section: 4, questionText: 'System 1 thinking is characterized as fast and _____.', type: 'fill_blank', correctAnswer: 'intuitive', explanation: 'System 1: fast and intuitive.'),
  IeltsListeningQuestion(id: 49, section: 4, questionText: 'The anchoring effect causes people to rely too heavily on the _____ piece of information.', type: 'fill_blank', correctAnswer: 'first', explanation: 'Anchoring = over-relying on initial info.'),
  IeltsListeningQuestion(id: 50, section: 4, questionText: 'The confirmation bias leads people to:', type: 'mcq', options: ['A) Seek information that contradicts their beliefs', 'B) Seek information that confirms their existing beliefs', 'C) Ignore all new information', 'D) Make random decisions'], correctAnswer: 'B', explanation: 'Confirmation bias = seeking confirming evidence.'),
  IeltsListeningQuestion(id: 51, section: 4, questionText: 'The sunk cost fallacy involves continuing an action because of _____ investment.', type: 'fill_blank', correctAnswer: 'previous', explanation: 'Sunk cost = past investment influencing decisions.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 52, section: 4, questionText: 'Loss aversion suggests that losses are felt approximately _____ times more strongly than equivalent gains.', type: 'fill_blank', correctAnswer: '2', explanation: 'Losses felt ~2x as strongly.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 53, section: 4, questionText: 'The availability heuristic makes people overestimate the likelihood of events that are:', type: 'mcq', options: ['A) Statistically common', 'B) Easily recalled from memory', 'C) Difficult to understand', 'D) Related to financial decisions'], correctAnswer: 'B', explanation: 'Based on ease of recall.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 54, section: 4, questionText: 'Groupthink occurs more frequently in highly _____ groups.', type: 'fill_blank', correctAnswer: 'cohesive', explanation: 'Groupthink in cohesive groups.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 55, section: 4, questionText: 'The lecturer mentions that experts are immune to cognitive biases.', type: 'true_false_ng', options: ['True', 'False', 'Not Given'], correctAnswer: 'False', explanation: 'Even experts are subject to biases.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 56, section: 4, questionText: 'The framing effect demonstrates that how options are _____ influences choices.', type: 'fill_blank', correctAnswer: 'presented', explanation: 'Framing = presentation influences decisions.'),
  IeltsListeningQuestion(id: 57, section: 4, questionText: 'What percentage of medical professionals showed anchoring bias in the study?', type: 'mcq', options: ['A) 35%', 'B) 45%', 'C) 55%', 'D) 65%'], correctAnswer: 'D', explanation: '65% showed anchoring bias.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 58, section: 4, questionText: 'Nudge theory was developed by Thaler and _____.', type: 'fill_blank', correctAnswer: 'Sunstein', explanation: 'Thaler and Sunstein.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 59, section: 4, questionText: 'The lecturer recommends using a _____ checklist to counteract biases in decision-making.', type: 'fill_blank', correctAnswer: 'pre-mortem', explanation: 'Pre-mortem checklist.', difficulty: 'hard'),
  IeltsListeningQuestion(id: 60, section: 4, questionText: 'According to the lecture, debiasing strategies should be:', type: 'mcq', options: ['A) Applied only in financial contexts', 'B) Practiced regularly across different domains', 'C) Used only by psychologists', 'D) Avoided in group settings'], correctAnswer: 'B', explanation: 'Regular practice across domains.', difficulty: 'hard'),
];
