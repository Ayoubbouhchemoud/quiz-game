interface RawQuestion {
  text: string
  options: string[]
  correctIndex: number
  category: string
}

const QUESTION_POOL: RawQuestion[] = [
  { text: 'Which country has the most official languages?', options: ['India', 'South Africa', 'Bolivia', 'Switzerland'], correctIndex: 2, category: 'Geography' },
  { text: 'What year was the first-ever written constitution adopted?', options: ['1215', '1639', '1776', '1789'], correctIndex: 1, category: 'History' },
  { text: 'Which novel is written entirely in the second person?', options: ['If on a winter\'s night a traveler', 'Bright Lights, Big City', 'The Night Circus', 'House of Leaves'], correctIndex: 1, category: 'Literature' },
  { text: 'In which language does the word "saudade" have no direct English translation?', options: ['Spanish', 'Italian', 'Portuguese', 'Romanian'], correctIndex: 2, category: 'Language' },
  { text: 'What is the only country whose name starts with "Q"?', options: ['Qatar', 'None', 'Qatar and one other', 'Qatar, and there is no other'], correctIndex: 1, category: 'Geography' },
  { text: 'Which artist sold a banana taped to a wall for $120,000?', options: ['Damien Hirst', 'Banksy', 'Maurizio Cattelan', 'Jeff Koons'], correctIndex: 2, category: 'Art' },
  { text: 'What is the longest-running Broadway show in history?', options: ['The Phantom of the Opera', 'Chicago', 'The Lion King', 'Wicked'], correctIndex: 2, category: 'Pop Culture' },
  { text: 'Which invention predates the other?', options: ['Printing press predates compass', 'Compass predates printing press', 'Both appeared the same century', 'Neither — both are from ancient China but the compass is older'], correctIndex: 1, category: 'History' },
  { text: 'What does the "HTTP 418" status code mean?', options: ['Request Timeout', 'Teapot', 'I\'m a Teapot', 'Unavailable for Legal Reasons'], correctIndex: 2, category: 'Technology' },
  { text: 'Which country drives on the left but is not a former British colony?', options: ['Japan', 'Thailand', 'Suriname', 'Both Japan and Thailand'], correctIndex: 0, category: 'Geography' },
  { text: 'Which word is the only English word ending in "-mt"?', options: ['Dreamt', 'Prompt', 'Attempt', 'Exempt'], correctIndex: 0, category: 'Language' },
  { text: 'What is the rarest M&M color?', options: ['Blue', 'Green', 'Brown', 'Red'], correctIndex: 2, category: 'Pop Culture' },
  { text: 'Which country has no rectangular flag?', options: ['Switzerland', 'Nepal', 'Both Switzerland and Nepal', 'Vatican City'], correctIndex: 1, category: 'Geography' },
  { text: 'The term "cromulent" was coined by which TV show?', options: ['The Simpsons', 'Family Guy', 'South Park', 'Futurama'], correctIndex: 0, category: 'Pop Culture' },
  { text: 'Which author wrote under the pseudonym "Currer Bell"?', options: ['Emily Brontë', 'Charlotte Brontë', 'Anne Brontë', 'George Eliot'], correctIndex: 1, category: 'Literature' },
  { text: 'What is the only letter that does not appear in any U.S. state name?', options: ['Q', 'X', 'Z', 'Both Q and X'], correctIndex: 0, category: 'Geography' },
  { text: 'Which film holds the record for most Academy Award nominations without a win?', options: ['The Turning Point', 'The Color Purple', 'Gangs of New York', 'The Irishman'], correctIndex: 0, category: 'Pop Culture' },
  { text: 'What is the meaning of the word "defenestration"?', options: ['To break a window', 'To throw someone out of a window', 'To cleanse heresy', 'To formally protest'], correctIndex: 1, category: 'Language' },
  { text: 'Which country is the only one to have won the FIFA World Cup in three different continents?', options: ['Brazil', 'Germany', 'Italy', 'France'], correctIndex: 1, category: 'Pop Culture' },
  { text: 'What is the smallest country by both area and population?', options: ['Monaco', 'Vatican City', 'San Marino', 'Liechtenstein'], correctIndex: 1, category: 'Geography' },
  { text: 'Which board game was originally called "The Checkered Game of Life"?', options: ['Checkers', 'The Game of Life', 'Chess', 'Backgammon'], correctIndex: 1, category: 'Pop Culture' },
  { text: 'The word "nerd" first appeared in which Dr. Seuss book?', options: ['Green Eggs and Ham', 'If I Ran the Zoo', 'Horton Hears a Who!', 'The Cat in the Hat'], correctIndex: 1, category: 'Literature' },
  { text: 'Which country has the longest coastline in the world?', options: ['Canada', 'Australia', 'Russia', 'Indonesia'], correctIndex: 0, category: 'Geography' },
  { text: 'What is the most stolen car in America?', options: ['Honda Civic', 'Toyota Camry', 'Ford F-150', 'Chevrolet Silverado'], correctIndex: 1, category: 'Pop Culture' },
  { text: 'Which composer was completely deaf by the time he wrote his 9th Symphony?', options: ['Mozart', 'Beethoven', 'Bach', 'Tchaikovsky'], correctIndex: 1, category: 'Art' },
  { text: 'What is the only planet named after a Greek god (not Roman)?', options: ['Mars', 'Venus', 'Uranus', 'Neptune'], correctIndex: 2, category: 'History' },
  { text: 'Which English word has the most definitions in the Oxford English Dictionary?', options: ['Run', 'Set', 'Go', 'Take'], correctIndex: 1, category: 'Language' },
  { text: 'Which country consumes the most chocolate per capita?', options: ['Belgium', 'Switzerland', 'Germany', 'Austria'], correctIndex: 1, category: 'Geography' },
  { text: 'The first webcam was invented to monitor…', options: ['Weather patterns', 'A coffee pot', 'Traffic', 'Laboratory mice'], correctIndex: 1, category: 'Technology' },
  { text: 'Which novelist had a pet cheetah named "Johnny"?', options: ['Ernest Hemingway', 'F. Scott Fitzgerald', 'Gabriel García Márquez', 'Virginia Woolf'], correctIndex: 0, category: 'Literature' },
]

export function getShuffledQuestions(count: number): RawQuestion[] {
  const shuffled = [...QUESTION_POOL].sort(() => Math.random() - 0.5)
  return shuffled.slice(0, count)
}

export const TOTAL_ROUNDS = 7
export const ROUND_TIME_SECONDS = 20
export const REVEAL_TIME_SECONDS = 5
export const MIN_PLAYERS = 2
export const MAX_PLAYERS = 4
