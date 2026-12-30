 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
2
CHAPTER 1
INTRODUCTION
Background of the study
An important function of the departments and registrar’s office prior to opening of
each semester is the creation of class schedules and course offerings. For the last three
years, the researcher, as a faculty, observed that the process of timetabling to perform such
function is a complex task due to constraints that must be satisfied. This task is currently
done traditionally at Technological University of the Philippines Cavite Campus (TUPC).
The process involves making a time board of each section. These slots are filled with papers
indicating the course. And this time board is only accessible by the Office of Academic
Affairs (OAA). Google Spreadsheet is also used for the department heads to make changes
and comments. If major changes must be made, meeting of department heads with the OAA
is done.
This traditional method of making class schedule often leads to delays, errors, and
inefficiencies, resulting in dissatisfaction among stakeholders and increased administrative
burden. Schedules are often finalized late, and changes are made even after the semester
starts. Some of the faculty members struggle with heavy teaching loads day and multiple
course preparations such as nine hours of teaching in a day and more than five preparations
in a semester, compromising instruction quality. A more efficient and fair scheduling
process is needed, taking into account faculty, room, and student availability. Nevertheless,
the university continuously improves the scheduling system. This study might contribute
on solving these challenges on making class schedules using approximation algorithms.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
3
There are existing effective approximation algorithms that can be used for
timetabling such as Genetic Algorithm, Ant Colony Optimization, and Simulated
Annealing (Abdipoor et al., 2023). These use probabilistic approach algorithms which
decreases the computation time. Although these algorithms do not always guarantee
optimum result, they result to nearly, or sometimes, optimal schedule. The algorithms
know that the schedule is better by comparison of the fitness of the previous selected
schedule to the current selection. Those fitness values are computed by meriting schedules
that satisfies constraints and penalizing, if otherwise (Abdipoor et al., 2023).
There are also studies that used Genetic Algorithm (Amine, 2019), Ant Colony
Algorithm (Mazlan et al., 2019), and Simulated Annealing (Subang et al, 2024) for time
tabling. Genetic algorithms mimic the natural selection and evolution where the classes are
represented as genes and the class schedules as chromosome (group of genes). This
includes the process of crossover, mutation, and selection to search for the optimal class
schedule. Ant colony optimization is based on the ants selecting their path when finding
food. Artificial ants are used for selecting the nodes (food) by depositing pheromones on
the nodes allowing them to converge to an optimal class schedule. Simulated annealing is
inspired by a heated metal and slowly cooled down to relieve internal stress. This
temperature represents the probability that the new class schedule will be selected despite
of having lower fitness value. This allows the algorithm to escape the local optima and find
the global optimum.
In this paper, dynamic node selection will be used since the weight of classes varies
every time a class is selected. A dynamic node selection is a process of selection of
weighted nodes, which represents a class, and the goal is to get the highest fitness score by
satisfying more constraints. For example, if a certain section already has four consecutive
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
4
hours of class, the nodes with the time slot immediately before and after the four-hour
block will be eliminated since more than four straight hours of class is not allowed.
The parameters of these algorithms can be adjusted that it can be tailored especially
for complex problems like making a schedule. Among those algorithms, there is still no
studies that states the most effective algorithm in terms of the fitness value and computation
time. Also, these scheduling systems does not include the schedules of irregular students.
In fact, in the study of Labuanan, et. al. (2019), they recommend improving and reformulate
the fitness function by considering the irregular students. The researcher thought that these
irregular students can be represented as one section. Meaning, merging of sections will be
involved if the irregular students are included on the classes of regular students. Also,
considering merging of sections, especially for sections with low number of students, could
lead to a more utilized teaching resource.
With this context, designing an effective and optimal class scheduling system is a
complex challenge for universities, as it requires balancing multiple factors, without
compromising institutional rules and academic policies. While traditional scheduling
techniques are often the option taken by concerned offices, these can be time-consuming,
error-prone and may lead to overlapping courses, faculty workload imbalance and underutilization of school facilities. Hence, a more reliable and data-driven alternative must be
explored, especially since the university has always to aimed to better serve its faculty and
students. Thus, the researcher aims to conduct this study to explore various algorithms for
effective class scheduling and contribute to the university’s commitment to improving its
processes and make the teaching-learning experience more enriching for its community.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
5
Statement of the Problem
The existing problem emphasizes the lack of an automated, graph-based and more
data-driven scheduling system, that utilizes advanced optimization techniques to balance
multiple constraints simultaneously. Hence, the researcher aims to conduct this study that
aims to fill that gap by developing and testing an optimization-based model that can
enhance the efficiency, and adaptability of the university’s scheduling process through the
exploration of the following algorithms: Genetic Algorithm, Ant Colony Optimization, and
Simulated Annealing.
To address this problem, the researcher has identified the following objectives of
the study.
Objectives of the Study
The main goal of this study is to compare three different algorithms for
optimization of class scheduling, namely: genetic algorithm, ant colony algorithm, and
simulated annealing, and determine which is the most efficient for application at the
Technological University of the Philippines Cavite Campus.
To achieve this, the study will pursue the specific objectives.
1. Describe the current scheduling system of the university in terms of factors
considered in its conduct, namely:
a. Faculty preferences
b. Faculty-related constraints
c. Student-related constraints
d. Course-related constraints
e. Time constraints
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
6
f. Room constraints
g. Irregular-student-related constraints
2. Construct a vertex-weighted graph that represents all feasible class schedules.
3. Develop dynamic node selection algorithms for class scheduling optimization
based on the concepts of:
a. Genetic Algorithm;
b. Ant Colony Optimization; and
c. Simulated Annealing.
4. Determine the fitness scores of the three algorithms in making a class schedule.
5. Determine if there is significant difference on the scores of the class schedule made
by each algorithm after adjusting parameters that affect computation time.
6. Propose changes to the current scheduling system based on results in the
comparison of the three algorithms.
Hypothesis
The following hypothesis of the study will be tested:
1. There is no significant difference on the scores of the class schedule made by each
algorithm after adjusting parameters that affect computation time
Scope and Limitations
The study will focus on the comparison of three different dynamic node selection
algorithms for class scheduling optimization in TUPC. These algorithms are named as:
Genetic Algorithm (GA), Ant Colony Optimization (ACO), and Simulated Annealing
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
7
(SA). These algorithms have adjustable parameters that are helpful as the rule and
regulations of the university may change over time. These algorithms are probabilistic
approach so running a code with same input parameters will not result to same class
schedules. The researcher will use R for coding and running algorithms.
Also, the fitness value of the algorithms will be based on the constraints in pursuant
of TUPC’s rules and regulation, the optimal schedules for different courses cited from other
studies, and the faculties’ preferences.
The research will also only use the data for the first semester of school year 2025
to 2026 including the number of sections, number of students per section, courses of each
section for that semester, faculty profile, the available rooms, the courses that irregular
students can enrol, and the class schedule made by the existing scheduling system.
The research will not search for the optimal class schedule as it is computationally
expensive, and no algorithm has been discovered for this. The study will rely on the results
of the probabilistic approach of the algorithms that may sometimes result to optimal
schedule.
Significance of the Study
The study will directly benefit Technological University of the Philippines Cavite
Campus as it aims to provide alternative ways of implementing its class scheduling system.
The following will also benefit from the study:
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
8
Administrators
The proposed scheduling system could be offered to the university administrators
as an alternative to the current system, with the goal of reducing conflicts and
errors, and be a more time-efficient strategy to create class schedule.
University Registrar
This study will provide insights to the university registrar on how technology can
be utilized to improve the scheduling system, and how various constraints can be
analyzed and integrated in the process to come up with optimal class schedules.
Future Researchers
The study can provide insights and future research opportunities that focus on
optimizing class schedules through the application of graph theory, machine
learning and computer technology.
Definition of Terms
The following are the important terms defined that were used in the study.
Adjacency Matrix. A square matrix, consists of 0’s and 1’s, that represents the graph. Each
column and rows represent the classes. Zero means that the classes
represented by the row and column numbers cannot be selected at the same
time; while one means the two classes can be selected at the same time.
Algorithms. A series of well-defined instructions that a computer can follow to generate a
class schedule with the highest fitness score as possible.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
9
Alpha. A number used in Ant Colony Optimization which indicates the importance of node
weight. Higher value means the algorithm will select the classes with most
soft constraints being satisfied.
Ant Colony Optimization. An algorithm based on the behaviour of ants when getting a
food. The vertices and edges of the graph are represented as food and trails,
respectively. Ants travel to the vertices of the graph while depositing
pheromones on the vertices they visit. Ants travel to next vertex
probabilistically based on the product of amount of pheromone and the
weight of the vertex. The algorithm will iterate this process to generate a
class schedule.
Beta. A number used in Ant Colony Optimization which indicates the importance of
amount of pheromone deposited. Higher value means that the algorithm
will select the classes that are mostly selected by the ants.
Chromosome. It refers to class schedules, composed of classes (genes), made by Genetic
Algorithm.
Class Schedule. A group of selected of classes.
Class. Represented as a node or vertex of a graph. A class has the following details: Day,
Time, Section, Course, Faculty, and Room.
Computation Time. The time, in seconds, that the algorithm takes to generate a class
schedule. It will be measured by the software and included on the code.
Constraints. It refers to different conditions that must be met especially to avoid conflicts
on schedules of students and faculty. It can be divided into two: hard and
soft constraints.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
10
Course. Used for coding an algorithm which refers to the subjects that the university offers.
These subjects are assigned as counting numbers.
Course-Related Constraints. These are constraints that considers the number of meetings
each week and number of hours per meeting. These includes: three fourhour meetings for twelve-hour laboratory subjects, one three-hour meeting
for three-hour laboratory subjects, one two-hour meeting for two-hour
lecture courses, one two-hour and one one-hour meetings for three-hour
lecture courses, two two-hour meetings for four-hour lecture courses, and
one two-hour and one three-hour meetings for five-hour lecture courses.
Crossover. A process in Genetic Algorithm, where new chromosomes (off-springs) are
made. The classes of an off-spring are randomly selected from the classes
of all chromosomes selected during selection process (parents). This
process also exploits the high fitness scores of the parent chromosomes.
Day. Used for coding an algorithm which refers to the days in a week. E.g. Day = 1 means
Monday, Day = 2 means Tuesday, etc.
Deloading. Refers to the number of teaching hours subtracted to the FTE of a faculty
especially with administrative function or having research load.
Dynamic Node Selection Algorithms. Refer to algorithms that can be used for selecting a
certain number of nodes from a larger number of vertices. In which the
edges of the graph can be eliminated one by one as the algorithm selects
nodes, especially considering constraints about succeeding class hours of
faculty and students.
Edge. A line that connects two vertices. An edge represents that two classes will not violate
any of the hard constraints when both are selected.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
11
Ellitism. Indicated as a counting number in Genetic Algorithm. Where it chooses the
highest fitness scorers among the chromosomes. The elite chromosomes
do not undergo the process of cross over and mutation. This process
preserves good class schedules.
Faculty. Used for coding an algorithm which refers to the faculties of the university. It
includes the full-time faculties, part-time faculties, and faculties with
administrative function. Those faculties are assigned as counting numbers.
Faculty Preferences. Those are soft constraints which includes: preferred time of teaching,
preferred section, and preferred number of overload hours.
Faculty With Administrative Function. Refers to the faculty with FTE of eight hours daily,
including the teaching hours. Their reporting time can be 7 am to 4 pm or
8 am to 5pm. Their overload must be outside of their reporting time to be
compensated as overload.
Faculty-Related Constraints. Those are constraints that includes the following: the courses
they can teach, their eligibility that affects the selection of classes, the
faculty cannot teach for more than four straight hours, the maximum
number of preparations, the maximum number of overload hours, their
academic rank, and the claiming of overload hours especially for faculty
with administrative function.
Fitness Score. An indicator how the generated class schedule satisfies different constraints
Full-Time Equivalent (FTE). Refers to the required hours of duty of a faculty. FTEs of fulltime faculty and faculty with administrative function differs.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
12
Full-Time Faculty. Refers to the faculty with FTE of 18 teaching hours and 7 non-teaching
hours weekly. Their time of duty is five hours a day and can be started at
any time of the day.
Generation. A term used for Genetic Algorithm that refers to one complete process of
Selection, Crossover, and Mutation.
Genetic Algorithm. An algorithm where the classes are represented as genes and a group
of selected classes are represented by chromosomes. These chromosomes
undergo crossover and mutation processes. Those chromosomes with
highest fitness scores are the only ones to survive on a generation. The
surviving chromosome with the highest fitness value after series of
generation will be chosen.
Graph. The whole picture of the timetabling problem which is represented as vertices and
edges. It represents all possible classes, that can be selected, as vertices.
Hard Constraints. These are constraints that are strictly implemented when making a
schedule such as a student cannot attend two different courses at the same
time.
Irregular Students. Refers to students that are not able to follows standard course sequence
due to repeating of courses or the university does not allow them to take
full load of units. Each irregular student is considered as one section.
Irregular-Students-Related Constraints. Refers to the constraints that makes the class
schedule conflict-free for irregular students.
Iteration. Term used in Ant Colony Optimization and Simulated Annealing which refers to
one whole process of the algorithm.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
13
Merged Class. A class with more than one section to maximize the number of students in
a class. It is done especially when the number of students on a section is
very few.
Mutation. A process of randomly replacing a class with another class in a chromosome.
This allows the Genetic Algorithm to explore new solutions.
Optimal Schedule. Refers to the class schedule suggested by the algorithms which
undergone iterative processes of randomly testing different class schedules
and selecting the schedule with the highest fitness value.
Overload. For full-time faculty and faculty with administrative function, it refers to the
excess number of teaching hours in comparison on the FTE. Overload of
more than 12 hours on faculty will be unpaid so the algorithm must not
exceed the faculty’s allowed overload, though compensated as leave.
Parameters. Refers to the value inputted on algorithms before they run. Changing these
parameters may affect the fitness scores and the computation time.
Part-Time Faculty. Refers to additional faculty to full fill the classes without faculty. They
are only paid during their teaching hours. So, the algorithm must lessen
their vacant time.
Pheromone. A number in Ant Colony Optimization which is one of the indicators of the
likelihood of a class to be selected by the ants. The more ants visit the
vertex, the higher the amount of pheromone.
Population Size. Refers to the number of class schedules that will be chosen during the
selection process in Genetic Algorithm.
R. A statistical and machine learning software that will be used for coding and running
algorithms to generate class schedules by considering different constraints.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
14
Regular Students. Refers to the students that follows the standard course sequence. Regular
students with same year level and program are represented as one section
as they have the same enrolled courses.
Room. Used for coding algorithm which refers to different rooms of the university. These
rooms sections are assigned as counting numbers.
Room-Related Constraints. These refers to the restriction of each room based on their
purpose. For example, a physics laboratory room cannot be used as lecture
room or laboratory for other subjects. The room capacity is also included
in this constraint.
Section. Used for coding algorithm which refers to a different year and sections of students.
Each of the irregular students are considered as one section as they have
different courses enrolled. These sections are assigned as counting
numbers.
Selection. A process of selecting class schedules probabilistically. Class schedules with
higher fitness scores have higher probability to be selected.
Simulated Annealing. An algorithm that is based on the concept of slowly cooling a hot
metal to avoid internal stress. This algorithm will select a class schedule
then computes the fitness score then compare to the current class schedule.
The algorithm will probabilistically select the new class schedule even the
current solution is better to be not stock on a local optimum. The selection
of lower scored class schedule is higher at start but gradually decreases as
the temperature cools down. The algorithm end when it reaches the final
temperature.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
15
Soft Constraints. These are constraints that is optional to implement such as faculty’s
preferred schedule of teaching.
Student-Related Constraints. These are constraints that include: students cannot attend
class for four straight hours, their vacant time must be not more than two
hours, minimize successive hard courses and retaining same room for
classes with same course.
Temperature. A number used for Simulated Annealing which indicates the likelihood that
a low scored class schedule will be selected over the better schedule.
Lower temperatures means that the algorithm will select the class schedule
that has higher fitness score.
Time. Used for coding algorithm which refers to the time when class starts. Each of these
values represents an hour of class. E.g. Time = 14 means 2 pm to 3 pm
class hour.
Time Constraints. These are constraints that refers to the time availability of the university
for classes. It also includes the restriction of classes at 7am to 8am to give
time for the flag ceremony and during the campus break which is every
Wednesday 11 am to 1 pm weekly.
Vertex. Refers to the nodes of a graph which represents a class.
Vertex-Weighted Graph. A graph where the vertices have weights that are computed by
how many soft constraints each vertex satisfies. Higher weight of vertex
means the higher chance that the algorithms will select it.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
16
Theoretical Framework
This study follows a framework where all possible classes will be represented as a
vertex-weighted graph. This graph is composed of edges and vertices. The vertices
represent the classes. The edges of the graph represent the satisfied hard constraints and
the weights of the vertices represents the satisfied soft constraints.
The vertex-weighted graph will undergo dynamic node selection. Three metaheuristic approaches will be used for this paper namely: Genetic Algorithm, Ant Colony
Optimization, and Simulated Annealing. Parameter tuning of each algorithm is one of the
crucial steps to generate a class schedule that satisfies the constraints, which is measured
by the fitness score.
The fitness scores will be compared on different algorithms while considering a
covariate, the computation time. The computation time may vary depending on the
parameters used on an algorithm. Finally, as the algorithm selects the class schedule with
the highest fitness score. The generated course time table will be the output of the dynamic
node selection.
Figure 1.1 Theoretical Framework
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
17
CHAPTER 2
LITERATURE REVIEW
This chapter presents the literature review of materials that are related to the
present study.
Factors Affecting Class Scheduling
In the study of Dela Cruz, R. in 2022, the researcher compared the third year
Bachelor of Science in Information Technology students at Laguna State Polytechnic
University – San Pablo City Campus in the morning and afternoon class of the course
Systems Analysis and Design. The paper found out that there is significant difference in
the academic performance of students in morning and afternoon shifts. According to the
data presented, students in the morning class got higher final grades than in the afternoon
class.
Cordis, A., and Barbara, Pierce. wrote a paper that compares the impact of class
schedule in the students’ performances between the quantitative and qualitative
classes. The data were collected from the administrative records offered by the College of
Business of Winthrop University located at South Carolina. The grades in all undergraduate
three-hour courses in the fall and spring semesters of 2012 and 2013 were considered.
Classes were classified into two. Quantitative disciplines include accounting, finance,
economic, and quantitative methods. While marketing, management, and general business
administration were classified as qualitative disciplines. It was found out that the class
times of courses under the quantitative discipline affects the student performance
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
18
significantly but not on the qualitative disciplines. The study also suggests that courses in
the quantitative discipline must be scheduled from 8:00 am to 11:30 am or early afternoon.
The paper of Muhammad, Sidnu, and Srinivasan in 2020 also concludes that students learn
better at morning and early afternoon in comparison of students at late afternoon classes.
The course that the students attend during the study requires skills that is associated with
the left brain such as mathematical skills and reasoning. This also supports the claim that
left hand side of the brain is more dominant during mornings.
Use of Graph Theory in Class Scheduling
There are studies that used metaheuristic algorithms such as Genetic Algorithm,
Ant Colony Optimization, and Simulated Annealing to automate the class scheduling.
In 2019, Gülcü, A. and Akkan, C. used Multi-Objective Simulated Annealing (MOSA)
algorithm to make a schedule using the International Timetabling Competition ITC-2007
data set. One of the objectives is this algorithm is to satisfy all hard constraints while
maximizing the implementation of soft constraints. So, the researchers approached this by
giving penalty on timetables that violates soft constraints such as:
• One-point penalty for each student above the room capacity;
• Five-point penalty for each number of meetings below the required number of
meetings of the course per week;
• Two-point penalty for each course with class hours assigned in not consecutive
periods; and
• One-point penalty for each course if the room assignment is not the same.
This algorithm outperforms the hybrid Multi-Objective Genetic Algorithm (MOGA) used,
by the research on their literature, for the same data set.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
19
In the paper of Amine, K., in 2019, the researcher concluded that Simulated
Annealing is a powerful tool for finding the optima compared to other metaheuristics but
slower when using some cooling schemes. Also, experimenting on different parameters is
still needed to get better results.
In 2019, genetic algorithm was used for class scheduling system of Isabela State
University – Main Campus in the study of Labuanan, F. R. E., Tapaoan, S. E., and
Camungao, R. Q. The software produced by the study was rated as functional and usable
for the person who makes class schedules. Also, one of the recommendations of the study
is to improve the algorithm by considering the irregular students’ schedules.
In the study of Chen, Y., Bayanati, M., Ebrahimi, M., and Khalijian, S. of 2022, they also
used genetic algorithm to make a time table that satisfies all constraints including the
students’ and professors’ preferences.
In 2024 study of Subang, K. N., Balaba, E. I.,and Agoylo, J. C., Jr., genetic
algorithm was also used for time tabling. The paper tests the algorithm by changing the
population size from 10 to 100. The results show that the computation time increases as
the population size increases. But the fitness value does not follow a clear trend with the
population size. The study recommends, based on their citation to Alnowaini, G., and
Aljomai, A. A. (2021), to use dynamic chromosome genetic algorithm to improve
accuracy.
Meanwhile, ant colony optimization algorithm was used in the study of Sidik, R.,
Fitriawati, M., Mauluddin, S., and A.Nursikuwagus, 2018, for selecting 175 schedules out
of 216 population schedules. In average, the algorithm takes 29.98 seconds with no conflict
on the generated schedule.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
20
Meta-Heuristic Approaches for University Timetabling Problem
Timetabling problem is a very complex problem due to its time complexity. Based
on the approach of this paper, the total number of possible combinations, 𝑁, that can be
selected can be computed as:
𝑁 =
𝑛!
(𝑛 − 𝑟)! 𝑟!
where 𝑛 is the total number of vertices that can be made or can be computed as the product
of the number of faculties, sections, courses, day, and time; while 𝑟 is the summation of
number of class hours of each section need to attend each week. The total number of class
hours per week per section is computed as the sum of all required hours per week of the
students’ enrolled courses.
The ideal way to get the optimum is to use a brute force approach. Meaning, the
system needs to compute the fitness of each possible combinations using the fitness
function. But since the number of combinations is still a very large, it will take years to
compute. For example, a university with classes from 8 am to 5 pm daily, Monday to Friday
weekly, with five sections, five courses with three hours per week requirement each, five
faculties, and five rooms, has a total permutation of 84 375. From that total number of
permutations, only 75 must be selected (five sections times five courses times three hours
each). That is more than 10260 combinations. The fastest computer in the world can do
1.102 quintillion operations per second (Brooks, 2024). If that computer is used, it takes
3.28 x 10234 years. That is more than the age of the universe of 26.7 billion years according
to new research published in Monthly Notices of the Royal Astronomical Society journal
(Rizk, 2023). So, meta-heuristic approach can be used to suggest possible optimum
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
21
schedule in shorter amount of time. These algorithms will not guarantee the optimum result
but near to optimum.
In the paper of Abdipoor, et al. (2023), they discussed different meta-heuristic
approaches for timetabling on universities. Meta-heuristic approaches can be classified into
three; Single Solution-Based, Population-Based, and Hybrid. Single solution-based
approach focuses on improving a single solution iteratively while trying to escape on a
local optimum. Some of the examples under this category are Simulated Annealing, Tabu
Search, and Large Neighborhood Search. Population-based approach randomly selects a
set of solutions and improves these solutions to search for the optimum. This approach can
be divided further into two: Evolutionary Algorithms and Swarm Intelligence.
Evolutionary algorithms include the Genetic Algorithm and Biogeography-Based
Optimization. While Swarm Intelligence has Particle Swarm Optimization, Ant Colony
Optimization, and Cuckoo Search. Hybrid approaches are combinations of the said
approaches. It can also be divided into two: Integrative and Collaborative. The metaheuristic approach categories for course timetabling is shown below, taken from the paper
of Abdipoor, et al. (2023)
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
22
Figure 2.1 Meta-Heuristic Approach Categories in University Course Timetabling Problem
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
23
Genetic Algorithm
Genetic algorithm was inspired by John Hollands book entitled “Natural and
Artificial Systems published in 1975 (Cook, 2014). This algorithm mimics the Theory of
Natural Selection of Charles Darwin. The vertices of the graph and the selected node are
represented as genes and chromosomes, respectively. The algorithm run on successive
generations, where each generation consists a set of chromosomes. The first step of the
algorithm is the initialization. This is where the parameters are encoded such as crossover
and mutation probabilities, population size, elitism, and number of generations. The
algorithm then proceeds on the first generation where initial selection of chromosomes is
done. Then those class schedules, represented as chromosomes, are tested using the fitness
function. Elitism parameter implies the number of chromosomes who will survive each
generation after undergone on fitness function. Then the surviving chromosomes will have
offspring and undergo crossover where the genes of the parent chromosomes are shared to
an offspring. Then the offspring undergo mutation where some of the genes of the
chromosomes may be replaced by another gene, which is the vertices in this paper. The
process repeats until a required number of generations is reached. And finally, the
chromosome with the highest fitness value will be selected as the best schedule. (Bahbouh,
2023)
Increasing the probability of the mutation and increasing population size give
better result. But larger population size can result to longer computation times. (Bahbouh,
2023)
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
24
Figure 2.2 Process Flow for Genetic Algorithm
Ant Colony Optimization
Ant colony optimization was developed by Marco Dorigo of Belgium on his 1992
Ph.D thesis. This algorithm was inspired by an army of ants who leaves traces of
pheromones, which can be used by ants to decide which way to walk when finding food.
The vertices are represented by the food and the pheromone trails represent the edges of
the graph. (Cook, 2014)
In this paper, all nodes will have a single ant that will travel and select the required
number of vertices. There are two factors that the ants need to consider when selecting the
next vertex. First is the weight of the vertex, 𝜂𝑖
, and then the amount of pheromone, 𝜏𝑖
. The
higher the product of the two, the higher the probability that an ant choose that next vertex.
At first iteration, the amount of pheromone on each vertex is a random number from zero
to one. Also, there are parameter called as 𝛼 and 𝛽 which affects the importance of the
node weight and amount of pheromone, respectively. The probability of the next vertex to
be selected by the ant can be computed as:
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
25
𝑃𝑖 = {
𝜂𝑖
𝛼
𝜏𝑖
𝛽
∑ 𝜂𝑖
𝛼𝜏𝑖
𝛽
, 𝑖𝑓 𝑣𝑒𝑟𝑡𝑒𝑥 𝑖 𝑖𝑠 𝑢𝑛𝑣𝑖𝑠𝑖𝑡𝑒𝑑
0, 𝑖𝑓 𝑡ℎ𝑒 𝑣𝑒𝑟𝑡𝑒𝑥 𝑖 𝑖𝑠 𝑎𝑙𝑟𝑒𝑎𝑑𝑦 𝑣𝑖𝑠𝑖𝑡𝑒𝑑
This probabilistic choice does not guarantee optimal solution. But as the iterations is
processed, the sub optimal solutions can be found. (Gaertner and Clark, 2005). The amount
of pheromone increases as more ants visited or selected the vertex. The pheromone
deposited by each ant can be calculated with respect to the ants’ rank, 𝑅𝑘. The ranking is
based on the fitness value of the solution that the ant explored. 𝑅𝑘 = 1 will be given to the
ant that gives the schedule with the highest fitness value. If two or more ants have equal
fitness values, they will share their average rank. Pheromone deposited, Δ𝜏𝑘, of each ant
can be calculated as the reciprocal of their rank. (Jablaoui et al., 2021). Mathematically,
Δ𝜏𝑘 =
1
𝑅𝑘
After each iteration, evaporation of pheromones occurs. So, the amount of pheromone on
each vertex must be updated considering the evaporation factor of pheromones, 𝜌. The
updated amount of pheromone for each vertex will be:
𝜏𝑖𝑛𝑒𝑤 = 𝜌𝜏𝑖𝑜𝑙𝑑 +∑Δ𝜏𝑘
This new updated amount of pheromone will be used for the next iteration. Then the cycle
repeats for every iteration until the required number of iterations has reached. After the
reaching the number of iterations, fittest schedule produced by the ant will be selected.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
26
Figure 2.3 Process Flow of Ant Colony Optimization
Simulated Annealing
Simulated Annealing was introduced on the paper of Scott Kirkpatrick, Daniel
Gelatt, and Mario Vecchi to solve a 400-city travelling salesman problem. This algorithm
comes, with connection to statistical mechanics, from the idea of annealing where the
material is being heated and slowly cooling it to refine its molecular structure. Meaning,
the algorithm probabilistically accepts a solution and the probability is high at the start,
where the temperature is high. This is to explore other solutions and to be not trapped on a
local optimum. As the temperature cools down, the acceptance of the solution gets stricter.
(Cook, 2014).
The algorithm starts on an initial temperature and a single schedule, where its
fitness will be computed. Then probabilistically, one or more of the selected vertices from
the current solution will be replaced by other unselected vertices. This new candidate as
solution will be tested on the fitness function. If the new candidate will be selected as the
new solution if it has higher fitness value than the current solution. Otherwise, a
probabilistic acceptance function will be used:
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
27
𝑃(𝑎𝑐𝑐𝑒𝑝𝑡𝑎𝑛𝑐𝑒) = 𝑒
−
Δ𝐸
𝑇
Where Δ𝐸 is the move energetic variation which is computed as the fitness value of the
current solution minus the candidate solution. (Amine, 2019)
Mimicking the annealing process, where the material cools down as time pass by,
the temperature of the algorithm is reduced every iteration. The cooling scheme used for
this study is exponential cooling. This cooling scheme was authored by Lundy and Mees
in 1986. Mathematically,
𝑇𝑘 =
𝑇0
1 + 𝑘𝛽𝑇0
where 𝑇0 is the initial temperature, 𝑘 is the number of iterations, 𝑇𝑘 is the current
temperature at kth iteration, and 𝛽 as constant (cooling rate), always greater than zero, that
can be adjusted. (Amine, 2019)
Figure 2.4 Process Flow of Simulated Annealing
Synthesis:
The integration of meta-heuristic algorithms can be useful for faster and more optimal
course timetabling in a university. This efficiency of using algorithms will also be a great
help for the administrators to make a class schedules and disseminate the schedules on
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
28
time. Also, studies also suggest that right timing of different categories of courses affects
the students’ academic performance. Implementing the recommendations made by
researches is a challenge since these will add to the constraints that must be considered.
So, the researcher came up to an idea to use R software to run a code that can generate
optimal class schedule. Genetic Algorithm, Ant Colony Optimization, and Simulated
Annealing were algorithms selected by the researcher as they offer flexible parameter
tuning.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
29
CHAPTER 3
METHODOLOGY
This chapter includes the research design, respondents of the study, sampling
technique, research instruments, data gathering technique, and the statistical techniques
used in data analysis.
Research Design
This study will utilize a quantitative research design. Quantitative research is a
type of research that aims to quantify and generalize based on the data collected. Aside
from data collection, it requires data analysis, and interpretation of quantifiable data to
prove a hypothesis made by the study. (Ghanad, 2023)
There will be two independent variables in the study. First, the three algorithms
namely: Genetic Algorithm, Ant Colony Optimization, and Simulated Annealing. Second,
the computation time of the algorithms which can be controlled by tuning parameters of
the algorithms. The fitness scores of the generated class schedule after running the
algorithms will the dependent variables.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
30
Respondents of the Study
The respondents of the study are all the faculty members of Technological
University of the Philippines Cavite Campus. Their response on the survey will be used as
one of the constraints in the algorithms.
Research Procedure
The researcher will use R to make and run a code to make a weighted graph which
models all possible class schedules that can be made. R is a free statistical learning software
that can be used for data cleaning and processing, statistical analysis, machine learning, for
graph theory, and many more. The software will represent the graph as adjacency matrix.
The graph will consist of nodes which denote the following: day, time, section,
faculty, course, and room. These factors are represented as counting numbers. Specifically,
day and time are numbered as:
• Day: Monday = 1, Tuesday = 2, …, Friday = 5;
• Time: 8 am to 9 am = 8, 9 am to 10 am = 9, …, 11 am to 12 pm = 11,
12 pm to 1 pm = 12, 1 pm to 2 pm = 13, …, 6 pm to 7 pm = 18.
An ID will be assigned for each vertex or node of the graph which represents a class with
information about the day, time, course, section, faculty, and room that are assigned as
integers.
Figure 3.1 A Class that is Represented as Vertex of the Graph
ID=1: Day=1, Time=10,
Course=1, Section=5,
Faculty=2, Room=20
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
31
Some of the vertices will be eliminated if at least one of the following conditions are met:
• The course is not part of the faculty teaching area;
• The course is not enrolled by students of that section;
• The room is not suitable for the course;
• The faculty is not qualified to teach certain sections;
• The day and time are Monday, 7 am to 8 am to give time for flag ceremony; and
• The day and time are Wednesday, 11 am to 1 pm. This is a campus break.
This elimination process will reduce the computation time when running the algorithms.
The constraints can be divided into two kinds, hard and soft constraints. Hard
constraints must always be satisfied due to existing rules and regulations of the university
or due to implementation is not possible. The following must be checked on each pair of
nodes:
• Conflicts or overlapping schedule;
• The required number of hours per week on every course must be met;
• Merging the section where the total number of students will exceeds the room
capacity;
• The rooms differ for each meeting of a certain course and section; and
• Course-related constraints such as:
▪ three four-hour meetings for twelve-hour laboratory subjects,
▪ one three-hour meeting for three-hour laboratory subjects,
▪ one two-hour meeting for two-hour lecture courses,
▪ one two-hour and one one-hour meetings for three-hour lecture courses,
▪ two two-hour meetings for four-hour lecture courses, and
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
32
▪ one two-hour and one three-hour meetings for five-hour lecture courses.
If at least one of these conditions is present on the pair of nodes, there will be no edge in
between them. Figure 3.2 is an illustration of a graph with four vertices. There are two
conflicting classes which have no edges drawn. First, it shows that the class with ID=1
conflicts with the class with ID=3 since there must be only one faculty to teach “Course 1”
to “Section 5”. Second, the class with ID=3 is in conflict with the class having ID=4 due
to the constraint that faculty must not teach two different courses at the same time. While
all other classes have no conflict to other that leads to having an edge between each
vertices.
Figure 3.2 A Graph with Four Vertices and Four Edges
Adjacency matrix will be displayed in the software. 1 means there is an edge connecting
two vertices and 0 means otherwise. Also, there will be no edge that connects the vertex to
itself. The corresponding adjacency matrix for the graph above will be shown below.
Figure 3.3 Adjacency Matrix of a Graph with Four Vertices and Four Edges
ID=1: Day=1, Time=10,
Course=1, Section=5,
Faculty=2, Room=20
ID=2: Day=3, Time=10,
Course=2, Section=7,
Faculty=2, Room=20
ID=3: Day=1, Time=10,
Course=1, Section=5,
Faculty=3, Room=20
ID=4, Day=1, Time=10,
Course=2, Section=6,
Faculty=3, Room=20
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
33
The soft constraints will be the basis for the weight of the vertices. Initially, classes
will have a weight of 100 points then points will be added as they satisfy soft constraints.
The following are the constraints and the weight that must be added on the nodes if the
constraint is satisfied:
• Faculty preferences such as:
▪ Faculty prefer teaching the section (2 points); and
▪ Faculty prefer the day and time of teaching (2 points)
• No hard course at 7 am to 8 am nor 4 pm and onwards (5 points).
The academic rank of the faculty (e.g. instructor, associate professor, assistant professor,
and professor) and the faculty with administrative function will be also considered for
prioritization of their preferences. The additional points for faculty preferences will be
doubled for associate professors, tripled for assistant professors and quadrupled for
professors. Another multiplication by two if the faculty have administrative function.
Mathematically, the weight of each class is computed as
𝑊𝑒𝑖𝑔ℎ𝑡 = 100 + 𝑀𝑢𝑙𝑡𝑖𝑝𝑙𝑖𝑒𝑟 × 𝑇𝑜𝑡𝑎𝑙 𝑃𝑜𝑖𝑛𝑡𝑠 𝑓𝑟𝑜𝑚 𝑆𝑎𝑡𝑖𝑠𝑓𝑖𝑒𝑑 𝐶𝑜𝑛𝑠𝑡𝑟𝑎𝑖𝑛𝑡𝑠
As an example, two faculties will be considered on scheduling. Faculty 1, an
associate professor with administrative function, prefers to teach from 12 pm to 5 pm every
Monday and prefers Sections 1 and 5 as a student. Meanwhile, Faculty 2, a full-time
instructor prefers to teach from 8 am to 2 pm every Monday and prefers Section 4. Course
2 is a hard subject while Course 1 is easy. Table 3.1 shows the details about eight classes
that will be used to generate a graph.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
34
Table 3.1 Details on Eight Classes
ID 1 2 3 4 5 6 7 8
Day 1 1 1 1 1 1 1 1
Time 13 17 17 16 15 13 16 15
Course 1 2 1 2 1 1 2 2
Section 2 5 4 2 2 4 4 1
Faculty 2 1 2 2 1 2 2 1
Room 20 20 20 20 20 20 20 20 Constraints
Preferred Time +2 +2 +2 +2
Preferred
Section +2 +2 +2 +2 +2
No Hard
Subjects After
4pm
+5
Multiplier 1 4 1 1 4 1 1 4
Weight 102 116 102 100 108 104 102 128
Figure 3.4 illustrates a weighted graph based on the information on Table 3.1.
Figure 3.4 Vertex-Weighted Graph
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
35
This will complete the graph representing all possible class schedules. This vertexweighted graph will be used for running algorithms. The computation time will start after
the creating a vertex-weighted graph and before running the algorithm. Then the time ends
after the algorithm gives the optimal class schedule.
Figure 3.5 Process of Selection of Nodes
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
36
The first step of the all the algorithms is the selection of classes. The selection of
classes will be random with uniform probability of being chosen. Figure 3.5 shows the
selection process to make a class schedule with blue-colored vertices as the selected
classes. A first node shall be selected and its edges. The nodes that are not adjacent to the
selected node will be eliminated on the selection, which is shown red colored classes in
Figure 3.5. The process will continue until no more nodes can be selected. The number of
selected nodes must be equal to the sum of the total hours per week of all sections,
otherwise, the software must select other vertices. These group of selected nodes are now
called as a class schedule.
Some of the edges can also be eliminated and weights of the vertices dynamically
change as the algorithm selects classes. The edges of the graph that violates the following
hard constraints will be eliminated during selection process:
• Students cannot attend class for more than four straight hours;
• Students must have at least one hour vacant from 10 am to 1 pm for lunch break;
• Students’ vacant time must be not more than 2 hours straight;
• Faculty cannot teach for more than four straight hours; and
• Faculty must have at least one hour vacant from 10 am to 1 pm for lunch break.
Also, penalty will be deducted on the weight of classes if the following soft constraints will
be violated. The following are the constraints with corresponding deduction:
• Hard courses must be spaced out with break or easy courses (10 points each
preceding hard subject for each section);
• Number of preparations of a faculty must be minimized (2 points for each
preparation each faculty);
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
37
• Each class room assignment must be the same (1 point each class); and
• Each three-unit or more lecture class meeting is twice a week (10 points penalty
each class if once a week).
To summarize, the fitness score of each generated class schedule will be sum of the
adjusted weights of classes selected.
Parents Offsprings
Figure 3.6 Crossover Process Between Two Class Schedules
One of the processes in genetic algorithm is the crossover. This involves that
exchanging of classes between the class schedules within a population. But the software
Crossover
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
38
must ensure that this exchanging of classes must still have no hard constraints violated,
otherwise, exchanging of classes will not be done. Figure 3.6 shows the crossover process
between two classes. The class schedules on the left (parents) recombine their classes to
make new class schedules (offsprings).
Figure 3.7 Mutation Process for a Class Schedule
Also, mutation process can probabilistically occur in genetic algorithm. This refers
to the replacing random class on one or more of the classes in a class schedule. But the
software must also ensure that there will be no hard constraints to violate before accepting
the mutation.
The process of selection, crossover, and mutation are done every iteration or also
called as the generation in genetic algorithm. This process will be iterated until the
maximum number of iterations is reached.
The ant colony optimization involves placing artificial ants at random nodes as
starting point. The vertices are initially having pheromones deposited. Then each ant must
select the next class which is probabilistically selected using the formula:
𝑃𝑖 = {
𝜂𝑖
𝛼
𝜏𝑖
𝛽
∑ 𝜂𝑖
𝛼𝜏𝑖
𝛽
, 𝑖𝑓 𝑣𝑒𝑟𝑡𝑒𝑥 𝑖 𝑖𝑠 𝑢𝑛𝑣𝑖𝑠𝑖𝑡𝑒𝑑
0, 𝑖𝑓 𝑡ℎ𝑒 𝑣𝑒𝑟𝑡𝑒𝑥 𝑖 𝑖𝑠 𝑎𝑙𝑟𝑒𝑎𝑑𝑦 𝑣𝑖𝑠𝑖𝑡𝑒𝑑
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
39
where 𝜂 and 𝜏 are the weights and the amounts of pheromone on each node. This selection
proceeds, while adding pheromones to the selected classes, until the required number of
classes have been selected by each ant.
ID 𝜼𝒊 𝝉𝒊 𝜼𝒊
𝜶𝝉𝒊
𝜷 𝑷𝒊
1 102 1 102 0.118
2 116 1 116 0.135
3 102 1 102 0.118
4 100 1 100 0.116
5 108 1 108 0.125
6 104 1 104 0.121
7 102 1 102 0.118
8 128 1 128 0.148
∑𝜼𝒊
𝜶𝝉𝒊
𝜷 862
ID 𝜼𝒊 𝝉𝒊 𝜼𝒊
𝜶𝝉𝒊
𝜷 𝑷𝒊
1 102 1 102 0.163
2 116 1 116 0.185
3 102 1 102 0.163
4 100 1 100 0.160
5 108 1 0 0.000
6 104 1 104 0.166
7 102 1 102 0.163
8 128 1 0 0.000
∑𝜼𝒊
𝜶𝝉𝒊
𝜷 626
ID 𝜼𝒊 𝝉𝒊 𝜼𝒊
𝜶𝝉𝒊
𝜷 𝑷𝒊
1 102 1 102 0.250
2 116 1 0 0.000
3 102 1 0 0.000
4 100 1 100 0.245
5 108 1 0 0.000
6 104 1 104 0.255
7 102 1 102 0.250
8 128 1 0 0.000
∑𝜼𝒊
𝜶𝝉𝒊
𝜷 408
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
40
ID 𝜼𝒊 𝝉𝒊 𝜼𝒊
𝜶𝝉𝒊
𝜷 𝑷𝒊
1 102 1 0 0.000
2 116 1 0 0.000
3 102 1 0 0.000
4 100 1 100 0.495
5 108 1 0 0.000
6 104 1 0 0.000
7 102 1 102 0.505
8 128 1 0 0.000
∑𝜼𝒊
𝜶𝝉𝒊
𝜷 202
ID 𝜼𝒊 𝝉𝒊 𝜼𝒊
𝜶𝝉𝒊
𝜷 𝑷𝒊
1 102 1 0 -
2 116 1 0 -
3 102 1 0 -
4 100 1 0 -
5 108 1 0 -
6 104 1 0 -
7 102 1 0 -
8 128 1 0 -
∑𝜼𝒊
𝜶𝝉𝒊
𝜷 0
ID 𝜼𝒊 𝝉𝒊 𝜼𝒊
𝜶𝝉𝒊
𝜷 𝑷𝒊
1 102 1 102 0.094
2 116 1 116 0.107
3 102 1.5 153 0.142
4 100 1 100 0.093
5 108 1 108 0.100
6 104 1.5 156 0.144
7 102 1.5 153 0.142
8 128 1.5 192 0.178
∑𝜼𝒊
𝜶𝝉𝒊
𝜷 1080
Figure 3.8 One Iteration of Ant Colony Optimization using One Ant
Figure 3.8 shows how the ant colony optimization works using a single ant with parameters
𝛼=1, 𝛽=1, evaporation rate 𝜌=0.5, and pheromone deposit by the ant Δ𝜏 = 1. This iteration
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
41
will be repeated using the updated pheromones until the maximum number of iterations is
reached. The pheromone updates after every iteration using the formula:
𝜏𝑖𝑛𝑒𝑤 = 𝜌𝜏𝑖𝑜𝑙𝑑 +∑Δ𝜏𝑘
The classes with the highest pheromone count will be selected by the algorithm after the
maximum number of iterations is reached.
Another algorithm that will be used in this paper is the simulated annealing. This
algorithm is inspired by slowly cooling a heated metal to reduce the internal stress. The
temperature in this algorithm corresponds to the probability that a worse solution will be
selected over the better solutions. The higher the temperature, the higher the chance of
selecting the class schedule with lower fitness value. The algorithm starts on an initial
temperature and the process of selection of class schedule that is labeled as the old solution.
Then another class schedule will be compared to the old solution. The new solution will be
accepted when the new class schedule has a higher fitness value than the old. Otherwise,
the algorithm probabilistically accepts or rejects the new class schedule using the formula:
𝑃(𝑎𝑐𝑐𝑒𝑝𝑡𝑎𝑛𝑐𝑒) = 𝑒
−
Δ𝐸
𝑇
For example, in Figure 3.9, a class schedule was made from the selection process in which
the fitness value is 450. Then as the classes are randomly selected and replaced by another
classes. In the example, the new class schedule has a fitness value of 436 which is smaller
than the old schedule. Even the new solution gives the lower fitness value, with Δ𝐸 =
450 − 436 = 14, there is e
−
14
1000 = 98.61% chance that it will be selected for the next
iteration if the temperature used is 1000.
 De La Salle University - Dasmariñas
 COLLEGE OF SCIENCE AND COMPUTER STUDIES
GRADUATE STUDIES
42
Figure 3.9 Old (Left) and New (Right) Solutions
Next, the temperature will decrease its value as it slowly cools down. The new temperature
will be computed as follows:
𝑇𝑘 =
𝑇0
1 + 𝑘𝛽𝑇0
where 𝑘 and 𝛽 are the number of iterations completed and the cooling rate, respectively.
The iteration will be repeated until the minimum temperature is met. The last class schedule
selected will be considered as the optimum schedule from the algorithm.
For each algorithm, the researcher will run 35 trials for each algorithm. The fitness
scores computed from different trials of running the algorithms will be recorded with its
corresponding computation time.
Research Instrument
The researcher will use a questionnaire for the basis of constraints used for
scheduling. The questionnaire includes the subjects they are teaching, deloading hours,
academic rank, and their preferred section, schedule of teaching, and number of hours for
overload.