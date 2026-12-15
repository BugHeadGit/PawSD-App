const appVersion = '0.0.1';
const developerName = 'Muhammad Al Farid Saputra';
const githubUrl = 'https://github.com/BugHeadGit/PawSD-App.git';
const tiktokUrl = 'https://www.tiktok.com/@kepalabug?_r=1&_t=ZS-9CF5nqtMy0O';

class Fact {
  const Fact(this.title, this.body);

  final String title;
  final String body;
}

const facts = [
  Fact(
    '100% free.',
    'PawSD costs nothing. If someone asks you to pay for it, it is not the real app.',
  ),
  Fact(
    'One official source.',
    'The only place to download PawSD is its official GitHub repository. Copies from anywhere else can be modified or unsafe.',
  ),
  Fact(
    'Made by one person.',
    'PawSD is developed by $developerName. Download links and updates are on his GitHub and TikTok.',
  ),
];
