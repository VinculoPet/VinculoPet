<p align="center">
  <img src="docs/capa.png" alt="Vínculo Pet" width="300">
</p>

# Vínculo Pet

Aplicativo mobile para uma ONG de proteção animal, desenvolvido em **Flutter** com **Firebase** para a disciplina de Computação para Dispositivos Móveis.

## Experimente

- 🌐 **Versão web:** https://vinculopet-9c25a.web.app

> Para instalar o APK, o Android pede para permitir a instalação de fontes desconhecidas.

## Funcionalidades

### Área pública
- **Adotar:** lista de animais com busca por nome ou cidade, filtro por espécie e tela de detalhes.
- **Candidatura de adoção:** formulário vinculado ao animal escolhido.
- **Lar Temporário:** formulário de inscrição com validação.
- **Doações:** meta da campanha (valores ilustrativos), opções de valor e chaves PIX com botão de copiar.
- **Notícias:** notícia em destaque e lista de eventos (adoção, castração etc.).
- **Contato:** dados da ONG e formulário de mensagem.

### Painel do administrador
- Login com Firebase Authentication.
- **CRUD de animais:** cadastrar, editar, marcar como adotado e remover.
- **CRUD de notícias:** publicar, editar e remover.
- Consulta de inscrições de lar temporário, candidaturas de adoção e mensagens de contato.

## Tecnologias
- Flutter e Dart
- Firebase Authentication
- Cloud Firestore (atualização em tempo real com `snapshots()`)
- ImageKit (hospedagem das imagens de animais e notícias)

## Prints

| Adoção | Detalhe | Notícias |
|---|---|---|
| ![](docs/prints/adocao.png) | ![](docs/prints/detalhes.png) | ![](docs/prints/noticias.png) |

| Doações | Painel admin | Gerenciar animais |
|---|---|---|
| ![](docs/prints/doacoes.png) | ![](docs/prints/admin.png) | ![](docs/prints/admin-animais.png) |

## Estrutura do projeto
```
lib/
 ├─ models/      # Animal, Noticia, InscricaoLar, Candidatura, Mensagem
 ├─ services/    # acesso ao Firestore e ao Authentication
 ├─ screens/
 │   ├─ public/  # telas do visitante
 │   └─ admin/   # telas do administrador
 ├─ widgets/     # componentes reutilizáveis
 └─ theme/       # cores e tema global
```

## Banco de dados (Firestore)

| Coleção | Leitura | Escrita |
|---|---|---|
| `animais` | pública | somente admin |
| `noticias` | pública | somente admin |
| `inscricoes` | somente admin | qualquer visitante (criar) |
| `candidaturas` | somente admin | qualquer visitante (criar) |
| `mensagens` | somente admin | qualquer visitante (criar) |

A segurança é aplicada pelas **regras do Firestore**, e não apenas pela interface do app.

### Imagens

As imagens ficam hospedadas no **ImageKit**, e o Firestore guarda apenas a **URL** de cada uma (campos `fotoUrl` e `imagemUrl`). Essa abordagem evita o limite de tamanho de documentos do Firestore e não exige o plano pago do Firebase Storage. No painel administrativo, o admin cola o link da imagem ao cadastrar um animal ou uma notícia.

## Como executar

Pré-requisitos: [Flutter SDK](https://flutter.dev) instalado (`flutter doctor` sem erros).

```bash
git clone https://github.com/VinculoPet/VinculoPet.git
cd VinculoPet
flutter pub get
flutter run
```

Para usar o **seu próprio** projeto Firebase, rode `flutterfire configure` e publique as regras do Firestore.

## Acesso ao painel administrativo

Toque no ícone de administrador no canto superior direito.

- **E-mail:** admin@vinculopet.com
- **Senha:** (ver nota da entrega)

## Fluxo de desenvolvimento
Cada funcionalidade foi desenvolvida em uma branch própria (`feature/...`) e integrada à `main`.