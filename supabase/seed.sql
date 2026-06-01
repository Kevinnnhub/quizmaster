-- QuizMaster — sample data
-- Run this AFTER schema.sql.
-- 5 categories, ~50 questions total. Safe to re-run; categories have an
-- ON CONFLICT clause and questions are unique by (category_id, question_text)
-- in practice (we don't enforce it at the DB level).

-- ---------------- Categories ----------------
insert into categories (name) values
  ('Science'),
  ('History'),
  ('Sports'),
  ('Geography'),
  ('Movies & TV')
on conflict (name) do nothing;

-- Convenience: capture category IDs into variables would require a function;
-- we instead reference them by sub-select to remain order-independent.

-- ---------------- Science (12) ----------------
insert into questions (category_id, question_text, option_a, option_b, option_c, option_d, correct_option, difficulty) values
((select id from categories where name='Science'),
 'What is the chemical symbol for gold?',
 'Gd','Au','Ag','Go','B','easy'),

((select id from categories where name='Science'),
 'Which planet has the most moons (as of 2024)?',
 'Jupiter','Saturn','Uranus','Neptune','B','medium'),

((select id from categories where name='Science'),
 'What gas do plants primarily absorb for photosynthesis?',
 'Oxygen','Nitrogen','Carbon dioxide','Hydrogen','C','easy'),

((select id from categories where name='Science'),
 'Approximately how fast does light travel in a vacuum?',
 '300,000 km/s','3,000 km/s','30,000 km/s','3,000,000 km/s','A','medium'),

((select id from categories where name='Science'),
 'The powerhouse of the cell is the…',
 'Nucleus','Ribosome','Mitochondrion','Golgi apparatus','C','easy'),

((select id from categories where name='Science'),
 'Which particle has a negative electric charge?',
 'Proton','Neutron','Electron','Positron','C','medium'),

((select id from categories where name='Science'),
 'Water boils at what temperature at sea level (in Celsius)?',
 '90°C','100°C','110°C','120°C','B','easy'),

((select id from categories where name='Science'),
 'How many bones are in the adult human body?',
 '186','206','226','246','B','medium'),

((select id from categories where name='Science'),
 'What is the most abundant gas in Earth''s atmosphere?',
 'Oxygen','Carbon dioxide','Nitrogen','Argon','C','medium'),

((select id from categories where name='Science'),
 'Which scientist proposed the three laws of motion?',
 'Albert Einstein','Galileo Galilei','Isaac Newton','Nikola Tesla','C','easy'),

((select id from categories where name='Science'),
 'What is the hardest naturally occurring substance?',
 'Quartz','Steel','Diamond','Titanium','C','easy'),

((select id from categories where name='Science'),
 'DNA stands for…',
 'Deoxyribonucleic acid','Dioxyribose nucleic acid','Deoxyribose nitrate','Deoxynitric acid','A','medium');

-- ---------------- History (12) ----------------
insert into questions (category_id, question_text, option_a, option_b, option_c, option_d, correct_option, difficulty) values
((select id from categories where name='History'),
 'In which year did World War II end?',
 '1942','1945','1948','1939','B','easy'),

((select id from categories where name='History'),
 'Who was the first President of the United States?',
 'Thomas Jefferson','Abraham Lincoln','George Washington','John Adams','C','easy'),

((select id from categories where name='History'),
 'The Great Wall of China was built primarily during which dynasty?',
 'Han','Tang','Ming','Qing','C','medium'),

((select id from categories where name='History'),
 'Which empire was ruled by Julius Caesar?',
 'Greek','Roman','Ottoman','Byzantine','B','easy'),

((select id from categories where name='History'),
 'In what year did the Berlin Wall fall?',
 '1987','1989','1991','1993','B','medium'),

((select id from categories where name='History'),
 'Who wrote the Communist Manifesto with Friedrich Engels?',
 'Vladimir Lenin','Leon Trotsky','Karl Marx','Joseph Stalin','C','medium'),

((select id from categories where name='History'),
 'The Renaissance began in which country?',
 'France','Italy','Spain','Germany','B','easy'),

((select id from categories where name='History'),
 'Which civilization built Machu Picchu?',
 'Aztec','Mayan','Inca','Olmec','C','medium'),

((select id from categories where name='History'),
 'Who was the first man to walk on the Moon?',
 'Buzz Aldrin','Yuri Gagarin','Neil Armstrong','Michael Collins','C','easy'),

((select id from categories where name='History'),
 'The Magna Carta was signed in what year?',
 '1066','1215','1492','1776','B','hard'),

((select id from categories where name='History'),
 'Who painted the ceiling of the Sistine Chapel?',
 'Leonardo da Vinci','Raphael','Michelangelo','Donatello','C','easy'),

((select id from categories where name='History'),
 'Which country gifted the Statue of Liberty to the United States?',
 'United Kingdom','France','Spain','Italy','B','easy');

-- ---------------- Sports (12) ----------------
insert into questions (category_id, question_text, option_a, option_b, option_c, option_d, correct_option, difficulty) values
((select id from categories where name='Sports'),
 'How many players are on a standard soccer team on the field?',
 '9','10','11','12','C','easy'),

((select id from categories where name='Sports'),
 'In which sport would you perform a slam dunk?',
 'Volleyball','Basketball','Tennis','Handball','B','easy'),

((select id from categories where name='Sports'),
 'How often are the Summer Olympic Games held?',
 'Every 2 years','Every 3 years','Every 4 years','Every 5 years','C','easy'),

((select id from categories where name='Sports'),
 'Which country has won the most FIFA World Cup titles (as of 2022)?',
 'Germany','Argentina','Italy','Brazil','D','medium'),

((select id from categories where name='Sports'),
 'In tennis, what does a score of 40-40 mean?',
 'Match point','Set point','Deuce','Tiebreak','C','medium'),

((select id from categories where name='Sports'),
 'How many rings are on the Olympic flag?',
 'Four','Five','Six','Seven','B','easy'),

((select id from categories where name='Sports'),
 'In golf, what is the term for one stroke under par on a hole?',
 'Eagle','Birdie','Bogey','Albatross','B','easy'),

((select id from categories where name='Sports'),
 'How many points is a touchdown worth in American football?',
 '3','6','7','8','B','easy'),

((select id from categories where name='Sports'),
 'Which country invented the sport of rugby?',
 'Ireland','Wales','England','New Zealand','C','medium'),

((select id from categories where name='Sports'),
 'In which sport is the Stanley Cup awarded?',
 'Basketball','Baseball','Ice hockey','Football','C','easy'),

((select id from categories where name='Sports'),
 'How long is a marathon (in kilometers, rounded)?',
 '32 km','38 km','42 km','50 km','C','medium'),

((select id from categories where name='Sports'),
 'Usain Bolt set world records in which two sprint distances?',
 '100m and 200m','100m and 400m','200m and 400m','60m and 100m','A','medium');

-- ---------------- Geography (10) ----------------
insert into questions (category_id, question_text, option_a, option_b, option_c, option_d, correct_option, difficulty) values
((select id from categories where name='Geography'),
 'What is the longest river in the world?',
 'Amazon','Nile','Yangtze','Mississippi','B','easy'),

((select id from categories where name='Geography'),
 'Mount Everest is located on the border of Nepal and which other country?',
 'India','China','Bhutan','Pakistan','B','medium'),

((select id from categories where name='Geography'),
 'Which is the smallest country in the world by area?',
 'Monaco','San Marino','Vatican City','Liechtenstein','C','medium'),

((select id from categories where name='Geography'),
 'The Sahara Desert is on which continent?',
 'Asia','Africa','Australia','South America','B','easy'),

((select id from categories where name='Geography'),
 'What is the capital of Australia?',
 'Sydney','Melbourne','Canberra','Perth','C','medium'),

((select id from categories where name='Geography'),
 'Which ocean lies between Africa and Australia?',
 'Atlantic','Pacific','Indian','Arctic','C','easy'),

((select id from categories where name='Geography'),
 'Which country has the largest population (as of 2024)?',
 'United States','India','China','Indonesia','B','medium'),

((select id from categories where name='Geography'),
 'The Amazon rainforest is mostly in which country?',
 'Peru','Colombia','Brazil','Venezuela','C','easy'),

((select id from categories where name='Geography'),
 'How many continents are there?',
 'Five','Six','Seven','Eight','C','easy'),

((select id from categories where name='Geography'),
 'Which European country is shaped like a boot?',
 'Greece','Italy','Spain','Portugal','B','easy');

-- ---------------- Movies & TV (10) ----------------
insert into questions (category_id, question_text, option_a, option_b, option_c, option_d, correct_option, difficulty) values
((select id from categories where name='Movies & TV'),
 'Who directed the 1994 film "Pulp Fiction"?',
 'Martin Scorsese','Quentin Tarantino','Steven Spielberg','David Fincher','B','easy'),

((select id from categories where name='Movies & TV'),
 'Which movie features the quote "I''ll be back"?',
 'RoboCop','Predator','The Terminator','Total Recall','C','easy'),

((select id from categories where name='Movies & TV'),
 'In "Friends", what is the name of Ross''s pet monkey?',
 'Marcel','Mojo','Bubbles','Charlie','A','medium'),

((select id from categories where name='Movies & TV'),
 'Which actor plays Iron Man in the Marvel Cinematic Universe?',
 'Chris Evans','Robert Downey Jr.','Chris Hemsworth','Mark Ruffalo','B','easy'),

((select id from categories where name='Movies & TV'),
 'The TV show "Breaking Bad" is set in which U.S. city?',
 'Phoenix','Albuquerque','El Paso','Las Vegas','B','medium'),

((select id from categories where name='Movies & TV'),
 'Which animated film features a clownfish searching for his son?',
 'Shark Tale','Finding Nemo','The Little Mermaid','Moana','B','easy'),

((select id from categories where name='Movies & TV'),
 'Who composed the iconic score for "Star Wars"?',
 'Hans Zimmer','John Williams','Howard Shore','James Horner','B','easy'),

((select id from categories where name='Movies & TV'),
 'In "The Lord of the Rings", what does Gollum call the One Ring?',
 '"My darling"','"Precious"','"Treasure"','"Sweetheart"','B','easy'),

((select id from categories where name='Movies & TV'),
 'Which series features the Stark, Lannister, and Targaryen houses?',
 'The Witcher','Vikings','Game of Thrones','The Crown','C','easy'),

((select id from categories where name='Movies & TV'),
 'What year did the first Toy Story film release?',
 '1993','1995','1997','1999','B','medium');
