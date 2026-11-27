# Minha Lista de Compras — P2 de Flutter

## Identificação

| Aluno | RA |
|---|---|
| Luiz Octavio Furlanis | 202510005 |
| João Augusto Furlanis | 202410062 |
| Augusto Henrique Vieira | 202410166 |

## Sobre o aplicativo

Aplicativo Android em Flutter que consulta um catálogo de produtos pela internet, permite montar
uma lista de compras que funciona sem conexão e restaura as preferências do usuário ao reabrir o app.

O app tem três abas na `NavigationBar`:

- **Catálogo**: lista os produtos da DummyJSON com nome, preço e imagem. Ao tocar em um produto, abre
  a tela **Detalhes**, com descrição e o botão **Adicionar à lista**. Mostra carregamento, erro com o
  botão **Tentar novamente** e lista vazia. O botão de atualizar faz um novo GET.
- **Minha lista**: itens gravados no SQLite, com quantidade (de 1 a 99), marcação de comprado ou
  pendente, exclusão com confirmação, subtotal de cada item e total estimado.
- **Configurações**: tema escuro e **Mostrar somente pendentes**, restaurados ao reabrir o app.

### De onde vem cada dado

- **API REST (DummyJSON)**: fornece o catálogo (`GET https://dummyjson.com/products?limit=20`) e os
  dados da tela de detalhes: `id`, `title`, `price`, `description` e `thumbnail`.
- **SQLite (`compras.db`, tabela `itens_compra`)**: guarda os itens da lista: `produto_id`, `nome`,
  `preco_centavos`, `quantidade` e `comprado` (0 = pendente, 1 = comprado). O preço é gravado em
  centavos, então subtotais e total usam apenas inteiros. A chave primária `produto_id` impede
  duplicatas. A lista funciona sem internet.
- **SharedPreferences**: guarda `tema_escuro` (bool, padrão `false`) e `somente_pendentes`
  (bool, padrão `false`). Os valores são lidos em `main()` antes do `runApp`.

### Organização do código

```
lib/
├── main.dart                          inicialização, tema (themeMode) e navegação
├── models/
│   ├── produto_remoto.dart            representa o JSON da API (fromJson)
│   └── item_compra.dart               representa um registro local (fromMap/toMap, subtotal, total)
├── services/
│   ├── produtos_api_service.dart      consulta HTTP com timeout e validação do JSON
│   └── preferencias_service.dart      lê e grava as duas preferências
├── data/
│   └── lista_compras_repository.dart  abre o SQLite e executa adicionar/listar/editar/excluir
├── screens/
│   ├── catalogo_page.dart             catálogo com FutureBuilder
│   ├── detalhes_page.dart             detalhes e "Adicionar à lista"
│   ├── lista_compras_page.dart        Minha lista, filtro, subtotais e total
│   └── configuracoes_page.dart        dois SwitchListTile
└── utils/
    └── formatacao.dart                formata centavos como "US$ 12.50"
test/
└── widget_test.dart                   testes de unidade (JSON, cálculo do total, validação)
```

## Como executar no Android

Requisitos: Flutter instalado (`flutter doctor` sem erros para Android) e um aparelho Android com
depuração USB ativada ou um emulador aberto.

```bash
cd minha_lista_de_compras
flutter pub get
flutter devices                 # copie o ID do aparelho/emulador Android
flutter run -d ID_DO_ANDROID
```

Dependências usadas: `http`, `sqflite`, `path` e `shared_preferences`. A permissão de internet está em
`android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Para conferir o código: `flutter analyze` e `flutter test`.

## Prática guiada — Capítulo 10 (seções 1 a 9)

1. Abri `https://dummyjson.com/products?limit=12` no navegador. A resposta é um objeto JSON e a lista
   de produtos fica na chave `products`. Cada produto tem os campos `id`, `title` e `price`, entre
   outros.
2. Executei o catálogo do capítulo (Projeto A) no Chrome (`flutter run -d chrome`) e abri a tela de
   detalhes de um produto.
3. Troquei `limit=12` por `limit=5` em `produtos_api_service.dart`, reiniciei o app e apareceram
   **cinco produtos**.
4. Simulei a falta de conexão e toquei em atualizar:
   apareceu a mensagem de erro. Desfiz o modo Offline, toquei em **Tentar novamente** e o catálogo
   voltou a carregar.

**Captura 1: catálogo com cinco produtos (`limit=5`)**

![Catálogo com cinco produtos](docs/capturas/pratica_limit5.png)

**Captura 2: mensagem de erro sem conexão**

![Mensagem de erro sem conexão](docs/capturas/pratica_erro.png)

### Como o JSON vira objetos `ProdutoRemoto`

1. `http.get` devolve a resposta. Se o `statusCode` não for 200, o serviço lança uma exceção.
2. `utf8.decode(resposta.bodyBytes)` transforma os bytes em texto, e `jsonDecode` converte esse texto
   em estruturas Dart: o documento vira um `Map<String, dynamic>`.
3. `dados['products']` acessa a lista aninhada. O serviço confere se ela é mesmo uma `List`.
4. `map` percorre cada item da lista e chama `ProdutoRemoto.fromJson`, que lê `id`, `title`,
   `price`, `description` e `thumbnail`. Como `id` e `price` chegam como `num`, são convertidos com
   `toInt()` e `toDouble()`. No fim, `toList()` gera a `List<ProdutoRemoto>` usada pela tela.

## Testes de aceitação (T1 a T7)

Executados em: **[PREENCHER: modelo do aparelho ou nome do emulador, versão do Android]**

Preços anotados no catálogo antes dos testes: produto 1 = **US$ [PREENCHER]**,
produto 2 = **US$ [PREENCHER]**.

| Teste | O que fazer | Resultado esperado | Resultado observado | Status |
|---|---|---|---|---|
| T1 | Com internet, abrir o Catálogo e tocar em um produto. | A lista carrega e a tela de Detalhes mostra o produto escolhido. | [PREENCHER] | [OK / Falhou] |
| T2 | Sem rede, tocar em atualizar. Religar a rede e tocar em Tentar novamente. | Aparece a mensagem de erro com o botão Tentar novamente; após religar a rede, o catálogo volta. | [PREENCHER] | [OK / Falhou] |
| T3 | Adicionar o mesmo produto duas vezes e abrir Minha lista. | A segunda vez avisa "Este produto já está na lista"; há uma única linha, com quantidade 1. | [PREENCHER] | [OK / Falhou] |
| T4 | Adicionar outro produto, alterar o primeiro para 3 unidades e tentar gravar 0 e 100. | Subtotal = 3 × preço; 0 e 100 são rejeitados ("Informe um número inteiro de 1 a 99") e a quantidade 3 é preservada. | [PREENCHER] | [OK / Falhou] |
| T5 | Marcar o primeiro como comprado e ligar Mostrar somente pendentes. | O item some da lista, mas o total continua somando os dois; ao desligar o filtro, ele volta riscado e como Comprado. | [PREENCHER] | [OK / Falhou] |
| T6 | Ligar tema escuro e filtro, fechar o app de verdade e reabrir. | Tema escuro e filtro continuam ligados; com o filtro desligado, o primeiro item segue comprado e com quantidade 3. | [PREENCHER] | [OK / Falhou] |
| T7 | Sem rede, abrir Minha lista, editar um item, cancelar uma exclusão e depois confirmar. | A edição funciona offline; Cancelar mantém o item; Excluir remove o item e atualiza o total. | [PREENCHER] | [OK / Falhou] |

> Preencha **Resultado observado** e **Status** somente depois de executar cada teste no Android.
> Se algum teste falhar, registre "Falhou" e descreva o que aconteceu.

## Vídeo

Link: **[PREENCHER: link do vídeo de até 5 minutos]**

O vídeo mostra o catálogo e os detalhes, a inclusão e a edição de um item, a ausência de duplicatas,
a alteração do tema e do filtro, a reabertura do app com as preferências restauradas e o uso da lista
sem conexão.
